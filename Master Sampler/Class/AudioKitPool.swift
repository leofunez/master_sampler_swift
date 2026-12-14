//
//  AudioKitPool.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 8/07/25.
//

import Foundation
import UIKit

final class AudioKitPlayerPool {
	static let shared = AudioKitPlayerPool()

	/// Number of simultaneous voices allocated per track. Four voices lets
	/// the same pad be hit 4 times in quick succession without cutting off
	/// earlier hits — true polyphony for both touch and MIDI input.
	private let voicesPerTrack: Int = 4

	/// voicesByTrack[trackName] = pool of voices (AudioKitPlayer instances)
	/// for that track. Round-robin index lives in nextVoiceIndex.
	private var voicesByTrack: [String: [AudioKitPlayer]] = [:]
	private var nextVoiceIndex: [String: Int] = [:]
	private var lastUsedTick: [String: UInt64] = [:]
	private var tick: UInt64 = 0

	// Serializes all access to voicesByTrack / nextVoiceIndex /
	// lastUsedTick / tick so the main queue (player, setGlobalVolume,
	// clearAll) and the background prewarm queue never mutate concurrently.
	private let poolLock = NSLock()

	// Dedicated serial queue for prewarm work — keeps file I/O and voice
	// creation off the main thread so UI layout and pad taps stay smooth.
	private static let prewarmQueue = DispatchQueue(
		label: "com.mastersampler.prewarm",
		qos: .userInitiated
	)

	// Master multiplier from VolumeState (DB 1...11 → 0...1).
	// Default 0.4 matches VolumeState.defaultDbValue 5.0.
	private(set) var globalVolume: Float = 0.4

	// Global repeat interval from RepeatState (level 0...10 → seconds).
	// Default 0.055 matches RepeatState.defaultLevel 5.0.
	private(set) var globalRepeatInterval: TimeInterval = 0.055

	private init() {}

	/// Hard cap on total voices across all tracks (iPhone 60, iPad 120).
	private var effectiveCap: Int { DeviceState.shared.isiPad ? 120 : 60 }

	/// Total number of allocated voices (used for cap enforcement).
	private var totalVoiceCount: Int {
		voicesByTrack.values.reduce(0) { $0 + $1.count }
	}

	/// Return a voice for `trackName`, allocating up to `voicesPerTrack`
	/// voices per track and cycling round-robin so simultaneous hits don't
	/// cut each other off. The returned voice already has its track volume
	/// applied and is marked as recently used.
	func player(for trackName: String, volume: Float) -> AudioKitPlayer {
		poolLock.lock()

		// Existing track — return next voice in round-robin.
		if var voices = voicesByTrack[trackName] {
			if voices.isEmpty {
				let voice = createVoiceLocked(trackName: trackName, volume: volume)
				poolLock.unlock()
				return voice
			}

			let idx = nextVoiceIndex[trackName] ?? 0
			let voice = voices[idx % voices.count]

			nextVoiceIndex[trackName] = (idx + 1) % voices.count
			voice.applyTrackVolume(volume)
			markUsedLocked(trackName)
			poolLock.unlock()

			return voice
		}

		// New track — enforce total voice cap before allocating.
		if totalVoiceCount >= effectiveCap {
			// Reclaim the least-recently-used voice from any track.
			guard let reclaimed = popLeastRecentlyUsedLocked() else {
				poolLock.unlock()
				return AudioKitPlayer()
			}

			let reclaimedTrack = reclaimed.trackName

			poolLock.unlock()

			// Reload happens OUTSIDE the lock (file I/O).
			reclaimed.noteRepeatInterval = globalRepeatInterval

			let loaded = reclaimed.reload(trackName: trackName, volume: volume, masterVolume: globalVolume)

			poolLock.lock()

			if loaded {
				voicesByTrack[trackName, default: []].append(reclaimed)

				if nextVoiceIndex[trackName] == nil { nextVoiceIndex[trackName] = 0 }

				markUsedLocked(trackName)
			} else {
				reclaimed.destroy()
			}

			poolLock.unlock()

			return loaded ? reclaimed : AudioKitPlayer()
		}

		poolLock.unlock()
		return createVoiceAndCache(trackName: trackName, volume: volume)
	}

	/// Create, load, and cache one voice for `trackName`. Runs the potentially
	/// slow file I/O OUTSIDE the lock.
	private func createVoiceAndCache(trackName: String, volume: Float) -> AudioKitPlayer {
		let voice = AudioKitPlayer()
		voice.noteRepeatInterval = globalRepeatInterval

		let loaded = voice.reload(trackName: trackName, volume: volume, masterVolume: globalVolume)

		poolLock.lock()
		if loaded {
			voicesByTrack[trackName, default: []].append(voice)

			if nextVoiceIndex[trackName] == nil { nextVoiceIndex[trackName] = 0 }

			markUsedLocked(trackName)
		} else {
			voice.destroy()
		}

		poolLock.unlock()

		return loaded ? voice : AudioKitPlayer()
	}

	/// Create and load one voice UNDER the lock (caller must hold poolLock).
	private func createVoiceLocked(trackName: String, volume: Float) -> AudioKitPlayer {
		let voice = AudioKitPlayer()
		voice.noteRepeatInterval = globalRepeatInterval

		let loaded = voice.reload(trackName: trackName, volume: volume, masterVolume: globalVolume)

		if loaded {
			voicesByTrack[trackName, default: []].append(voice)

			if nextVoiceIndex[trackName] == nil { nextVoiceIndex[trackName] = 0 }

			markUsedLocked(trackName)
		} else {
			voice.destroy()
		}

		return loaded ? voice : AudioKitPlayer()
	}

	/// Warm up voices with their own per-track volume.
	/// Dispatches async to main so it doesn't block the layout pass, and
	/// node creation stays on the correct thread. `completion` (optional)
	/// fires on the main queue once every pending track has been created —
	/// used by PadsView to gate pad visibility so the first tap never
	/// blocks on file I/O.
	func prewarm(tracks: [(name: String, volume: Float)], completion: (() -> Void)? = nil) {
		let pending = tracks.filter { voiceExists($0.name) == false }

		guard !pending.isEmpty else {
			if let completion {
				DispatchQueue.main.async { completion() }
			}
			return
		}

		let group = DispatchGroup()
		for track in pending {
			group.enter()
			Self.prewarmQueue.async { [weak self] in
				guard let self else {
					group.leave()
					return
				}
				// Re-check under lock on the background queue so we don't
				// double-create a voice that another thread just added.
				if self.voiceExists(track.name) == false {
					DispatchQueue.main.async { [weak self] in
						guard let self else {
							group.leave()
							return
						}
						if self.voiceExists(track.name) == false {
							_ = self.player(for: track.name, volume: track.volume)
						}
						group.leave()
					}
				} else {
					group.leave()
				}
			}
		}

		if let completion {
			group.notify(queue: .main) { completion() }
		}
	}

	func setGlobalVolume(_ master: Float) {
		globalVolume = min(max(master, 0), 1)
		poolLock.lock()

		let voices = voicesByTrack.values.flatMap { $0 }

		poolLock.unlock()

		// applyMaster is cheap (float stores); do it outside the lock.
		for voice in voices {
			voice.applyMaster(globalVolume)
		}
	}

	/// Update the repeat interval used by future `startNoteRepeat()` calls.
	/// Cheap fan-out; never called per tick.
	func setGlobalRepeatInterval(_ interval: TimeInterval) {
		globalRepeatInterval = min(max(interval, 0.03), 0.09)
		poolLock.lock()

		let voices = voicesByTrack.values.flatMap { $0 }

		poolLock.unlock()

		for voice in voices {
			voice.noteRepeatInterval = globalRepeatInterval
		}
	}

	var count: Int {
		poolLock.lock()

		let c = voicesByTrack.values.reduce(0) { $0 + $1.count }

		poolLock.unlock()

		return c
	}

	/// Stop any runaway note-repeat timers (e.g. device/set switch,
	/// backgrounding, or gesture cancelled while repeating).
	func stopAllNoteRepeats() {
		poolLock.lock()
		let voices = voicesByTrack.values.flatMap { $0 }

		poolLock.unlock()

		for voice in voices {
			voice.stopNoteRepeat()
		}
	}

	/// Disconnect every cached voice and empty the pool.
	/// Callers must re-fetch players afterwards (pool warms up again on demand).
	func clearAll() {
		poolLock.lock()
		let voices = voicesByTrack.values.flatMap { $0 }

		voicesByTrack.removeAll()
		lastUsedTick.removeAll()
		poolLock.unlock()

		for voice in voices {
			voice.destroy()
		}
	}

	// MARK: - Private

	/// Thread-safe read of whether a track has at least one allocated voice.
	private func voiceExists(_ trackName: String) -> Bool {
		poolLock.lock()
		let exists = !(voicesByTrack[trackName]?.isEmpty ?? true)

		poolLock.unlock()

		return exists
	}

	private func markUsedLocked(_ trackName: String) {
		tick &+= 1
		lastUsedTick[trackName] = tick
	}

	/// Removes and returns the least-recently-used voice from its track,
	/// or nil if the pool is empty. Caller must reload the returned voice
	/// OUTSIDE the lock.
	private func popLeastRecentlyUsedLocked() -> AudioKitPlayer? {
		guard let oldestTrack = lastUsedTick.min(by: { $0.value < $1.value })?.key,
		      var voices = voicesByTrack[oldestTrack],
		      !voices.isEmpty else {
			return nil
		}

		let voice = voices.removeFirst()

		voicesByTrack[oldestTrack] = voices

		if voices.isEmpty {
			voicesByTrack.removeValue(forKey: oldestTrack)
			lastUsedTick.removeValue(forKey: oldestTrack)
		}

		print("🧹 Reclaimed voice: '\(oldestTrack)' → (reload pending)")
		return voice
	}
}
