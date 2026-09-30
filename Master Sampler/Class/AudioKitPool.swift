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
	private var usageTimestamps: [String: Date] = [:]
	private let lock = NSLock()

	// Master multiplier from VolumeState (DB 1...11 → 0...1).
	// Default 0.4 matches VolumeState.defaultDbValue 5.0.
	private(set) var globalVolume: Float = 0.4

	// Global repeat interval from RepeatState (level 0...10 → seconds).
	// Default 0.055 matches RepeatState.defaultLevel 5.0.
	private(set) var globalRepeatInterval: TimeInterval = 0.055

	private init() {}

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	private var effectiveCap: Int { isTablet ? 120 : 60 }

	func player(for trackName: String, volume: Float) -> AudioKitPlayer {
		lock.lock()
		defer { lock.unlock() }

		if let existing = voicesByTrack[trackName] {
			usageTimestamps[trackName] = Date()

			existing.baseVolume = volume
			existing.applyMaster(globalVolume)
			existing.noteRepeatInterval = globalRepeatInterval

			return existing
		}

		if voicesByTrack.count >= effectiveCap {
			return reuseLeastRecentlyUsedVoice(for: trackName, volume: volume)
		}

		// Still room to grow: attach a brand-new voice. This only runs
		// while warming up the pool, never on a steady-state cache miss
		// once capacity is reached.
		let voice = AudioKitPlayer()

		voice.noteRepeatInterval = globalRepeatInterval
		voice.reload(trackName: trackName, volume: volume, masterVolume: globalVolume)

		voicesByTrack[trackName] = voice
		usageTimestamps[trackName] = Date()

		return voice
	}

	func setGlobalVolume(_ master: Float) {
		lock.lock()

		defer { lock.unlock() }

		globalVolume = min(max(master, 0), 1)

		for voice in voicesByTrack.values {
			voice.applyMaster(globalVolume)
		}
	}

	/// Update the repeat interval used by future `startNoteRepeat()` calls.
	/// Cheap fan-out (one Double store per cached voice); never called per tick.
	func setGlobalRepeatInterval(_ interval: TimeInterval) {
		lock.lock()

		defer { lock.unlock() }

		globalRepeatInterval = min(max(interval, 0.03), 0.09)

		for voice in voicesByTrack.values {
			voice.noteRepeatInterval = globalRepeatInterval
		}
	}

	var count: Int {
		lock.lock()

		defer { lock.unlock() }

		return voicesByTrack.count
	}

	/// Stop any runaway note-repeat timers (e.g. device/set switch,
	/// backgrounding, or gesture cancelled while repeating).
	func stopAllNoteRepeats() {
		lock.lock()

		let voices = Array(voicesByTrack.values)

		lock.unlock()

		for voice in voices {
			voice.stopNoteRepeat()
		}
	}

	/// Disconnect every cached voice and empty the pool.
	/// Callers must re-fetch players afterwards (pool warms up again on demand).
	func clearAll() {
		lock.lock()

		let voices = Array(voicesByTrack.values)

		voicesByTrack.removeAll()
		usageTimestamps.removeAll()

		lock.unlock()

		for voice in voices {
			voice.destroy()
		}
	}

	private func reuseLeastRecentlyUsedVoice(for trackName: String, volume: Float) -> AudioKitPlayer {
		guard let oldest = usageTimestamps.min(by: { $0.value < $1.value }) else {
			// Shouldn't happen once count >= cap, but don't leave the
			// caller without a voice if it somehow does.
			let voice = AudioKitPlayer()

			voice.noteRepeatInterval = globalRepeatInterval
			voice.reload(trackName: trackName, volume: volume, masterVolume: globalVolume)

			voicesByTrack[trackName] = voice
			usageTimestamps[trackName] = Date()

			return voice
		}

		let oldKey = oldest.key
		let voice = voicesByTrack.removeValue(forKey: oldKey)!
		usageTimestamps.removeValue(forKey: oldKey)

		print("🧹 Reassigned voice: '\(oldKey)' → '\(trackName)'")

		voice.noteRepeatInterval = globalRepeatInterval
		voice.reload(trackName: trackName, volume: volume, masterVolume: globalVolume)
		voicesByTrack[trackName] = voice
		usageTimestamps[trackName] = Date()

		return voice
	}
}
