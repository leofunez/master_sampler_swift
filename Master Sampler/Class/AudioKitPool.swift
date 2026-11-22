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

	private var voicesByTrack: [String: AudioKitPlayer] = [:]
	private var lastUsedTick: [String: UInt64] = [:]
	private var tick: UInt64 = 0

	// Serializes all access to voicesByTrack / lastUsedTick / tick so the
	// main queue (player, setGlobalVolume, clearAll) and the background
	// prewarm queue never mutate the dictionary concurrently.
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

	private var effectiveCap: Int { DeviceState.shared.isiPad ? 120 : 60 }

	func player(for trackName: String, volume: Float) -> AudioKitPlayer {
		poolLock.lock()
		if let existing = voicesByTrack[trackName] {
			existing.applyTrackVolume(volume)
			markUsedLocked(trackName)
			poolLock.unlock()
			return existing
		}

		let atCap = voicesByTrack.count >= effectiveCap
		if atCap, let voice = popLeastRecentlyUsedLocked() {
			poolLock.unlock()
			// Reload happens OUTSIDE the lock (file I/O) so we never block
			// other threads while decoding a wav.
			voice.noteRepeatInterval = globalRepeatInterval
			let loaded = voice.reload(trackName: trackName, volume: volume, masterVolume: globalVolume)
			poolLock.lock()
			if loaded {
				voicesByTrack[trackName] = voice
				markUsedLocked(trackName)
			} else {
				voice.destroy()
			}
			poolLock.unlock()
			return loaded ? voice : AudioKitPlayer()
		}
		poolLock.unlock()

		// Not at cap — create a fresh voice.
		let voice = AudioKitPlayer()
		voice.noteRepeatInterval = globalRepeatInterval
		let loaded = voice.reload(trackName: trackName, volume: volume, masterVolume: globalVolume)

		poolLock.lock()
		if loaded {
			voicesByTrack[trackName] = voice
			markUsedLocked(trackName)
		} else {
			voice.destroy()
		}
		poolLock.unlock()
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
		let voices = Array(voicesByTrack.values)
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
		let voices = Array(voicesByTrack.values)
		poolLock.unlock()
		for voice in voices {
			voice.noteRepeatInterval = globalRepeatInterval
		}
	}

	var count: Int {
		poolLock.lock()
		let c = voicesByTrack.count
		poolLock.unlock()
		return c
	}

	/// Stop any runaway note-repeat timers (e.g. device/set switch,
	/// backgrounding, or gesture cancelled while repeating).
	func stopAllNoteRepeats() {
		poolLock.lock()
		let voices = Array(voicesByTrack.values)
		poolLock.unlock()
		for voice in voices {
			voice.stopNoteRepeat()
		}
	}

	/// Disconnect every cached voice and empty the pool.
	/// Callers must re-fetch players afterwards (pool warms up again on demand).
	func clearAll() {
		poolLock.lock()
		let voices = Array(voicesByTrack.values)
		voicesByTrack.removeAll()
		lastUsedTick.removeAll()
		poolLock.unlock()
		for voice in voices {
			voice.destroy()
		}
	}

	// MARK: - Private

	/// Thread-safe read of whether a voice exists for a track.
	private func voiceExists(_ trackName: String) -> Bool {
		poolLock.lock()
		let exists = voicesByTrack[trackName] != nil
		poolLock.unlock()
		return exists
	}

	private func markUsedLocked(_ trackName: String) {
		tick &+= 1
		lastUsedTick[trackName] = tick
	}

	/// Removes and returns the least-recently-used voice, or nil if empty.
	/// Caller must reload the returned voice OUTSIDE the lock.
	private func popLeastRecentlyUsedLocked() -> AudioKitPlayer? {
		guard let oldest = lastUsedTick.min(by: { $0.value < $1.value }),
			  let voice = voicesByTrack.removeValue(forKey: oldest.key) else {
			return nil
		}
		lastUsedTick.removeValue(forKey: oldest.key)

		print("🧹 Reassigned voice: '\(oldest.key)' → (reload pending)")
		return voice
	}
}
