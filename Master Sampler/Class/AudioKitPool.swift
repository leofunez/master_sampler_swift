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
		if let existing = voicesByTrack[trackName] {
			existing.applyTrackVolume(volume)
			markUsed(trackName)
			return existing
		}

		if voicesByTrack.count >= effectiveCap {
			return reuseLeastRecentlyUsedVoice(for: trackName, volume: volume)
		}

		let voice = AudioKitPlayer()
		voice.noteRepeatInterval = globalRepeatInterval
		let loaded = voice.reload(trackName: trackName, volume: volume, masterVolume: globalVolume)
		
		if loaded {
			voicesByTrack[trackName] = voice
			markUsed(trackName)
			return voice
		} else {
			// Failed to load — destroy immediately. Do NOT cache: the next tap
			// will not find this track in voicesByTrack, so it will create a
			// fresh voice and try reload() again instead of getting stuck on
			// a permanently broken player.
			voice.destroy()
			let emptyVoice = AudioKitPlayer()
			emptyVoice.noteRepeatInterval = globalRepeatInterval
			return emptyVoice
		}
	}
	
	/// Warm up voices with their own per-track volume.
	/// Dispatches async to main so it doesn't block the layout pass, and
	/// node creation stays on the correct thread. `completion` (optional)
	/// fires on the main queue once every pending track has been created —
	/// used by PadsView to gate pad visibility so the first tap never
	/// blocks on file I/O.
	func prewarm(tracks: [(name: String, volume: Float)], completion: (() -> Void)? = nil) {
		let pending = tracks.filter { voicesByTrack[$0.name] == nil }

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
				if let self, self.voicesByTrack[track.name] == nil {
					// Voice creation must happen on the main thread for AudioKit
					// node safety, so dispatch the actual load back to main.
					DispatchQueue.main.async { [weak self] in
						guard let self else {
							group.leave()
							return
						}
						if self.voicesByTrack[track.name] == nil {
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
		for voice in voicesByTrack.values {
			voice.applyMaster(globalVolume)
		}
	}

	/// Update the repeat interval used by future `startNoteRepeat()` calls.
	/// Cheap fan-out (one Double store per cached voice); never called per tick.
	func setGlobalRepeatInterval(_ interval: TimeInterval) {
		globalRepeatInterval = min(max(interval, 0.03), 0.09)
		for voice in voicesByTrack.values {
			voice.noteRepeatInterval = globalRepeatInterval
		}
	}

	var count: Int {
		return voicesByTrack.count
	}

	/// Stop any runaway note-repeat timers (e.g. device/set switch,
	/// backgrounding, or gesture cancelled while repeating).
	func stopAllNoteRepeats() {
		for voice in voicesByTrack.values {
			voice.stopNoteRepeat()
		}
	}

	/// Disconnect every cached voice and empty the pool.
	/// Callers must re-fetch players afterwards (pool warms up again on demand).
	func clearAll() {
		let voices = Array(voicesByTrack.values)
		voicesByTrack.removeAll()
		lastUsedTick.removeAll()
		for voice in voices {
			voice.destroy()
		}
	}

	// MARK: - Private
	private func markUsed(_ trackName: String) {
		tick &+= 1
		lastUsedTick[trackName] = tick
	}

	private func reuseLeastRecentlyUsedVoice(for trackName: String, volume: Float) -> AudioKitPlayer {
		guard let oldest = lastUsedTick.min(by: { $0.value < $1.value }),
			  let voice = voicesByTrack.removeValue(forKey: oldest.key) else {
			// Shouldn't happen once count >= cap, but don't leave the
			// caller without a voice if it somehow does.
			let voice = AudioKitPlayer()
			voice.noteRepeatInterval = globalRepeatInterval
			voice.reload(trackName: trackName, volume: volume, masterVolume: globalVolume)
			voicesByTrack[trackName] = voice
			markUsed(trackName)
			return voice
		}

		let oldKey = oldest.key
		lastUsedTick.removeValue(forKey: oldKey)

		print("🧹 Reassigned voice: '\(oldKey)' → '\(trackName)'")

		voice.noteRepeatInterval = globalRepeatInterval
		let loaded = voice.reload(trackName: trackName, volume: volume, masterVolume: globalVolume)
		
		if loaded {
			voicesByTrack[trackName] = voice
			markUsed(trackName)
			return voice
		} else {
			// Failed to reload — destroy and do not cache. Next tap creates fresh.
			voice.destroy()
			let emptyVoice = AudioKitPlayer()
			emptyVoice.noteRepeatInterval = globalRepeatInterval
			return emptyVoice
		}
	}
}
