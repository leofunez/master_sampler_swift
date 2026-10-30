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

	// Master multiplier from VolumeState (DB 1...11 → 0...1).
	// Default 0.4 matches VolumeState.defaultDbValue 5.0.
	private(set) var globalVolume: Float = 0.4

	// Global repeat interval from RepeatState (level 0...10 → seconds).
	// Default 0.055 matches RepeatState.defaultLevel 5.0.
	private(set) var globalRepeatInterval: TimeInterval = 0.055

	private init() {}

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	private var effectiveCap: Int { isTablet ? 120 : 60 }

	// Hot path: O(1) dictionary lookup, no allocation, no side effects.
	// Volume and repeat interval are pushed lazily via setGlobalVolume /
	// setGlobalRepeatInterval — not recalculated on every tap.
	func player(for trackName: String, volume: Float) -> AudioKitPlayer {
		if let existing = voicesByTrack[trackName] {
			return existing
		}

		if voicesByTrack.count >= effectiveCap {
			return reuseLeastRecentlyUsedVoice(for: trackName, volume: volume)
		}

		let voice = AudioKitPlayer()
		voice.noteRepeatInterval = globalRepeatInterval
		voice.reload(trackName: trackName, volume: volume, masterVolume: globalVolume)
		voicesByTrack[trackName] = voice
		usageTimestamps[trackName] = Date()
		return voice
	}

	// Called from onAppear — dispatches async to main so it doesn't block
	// the layout pass, and node creation stays on the correct thread.
	func prewarm(tracks: [(name: String, volume: Float)]) {
		for track in tracks {
			guard voicesByTrack[track.name] == nil else { continue }
			DispatchQueue.main.async { [weak self] in
				guard let self, self.voicesByTrack[track.name] == nil else { return }
				_ = self.player(for: track.name, volume: track.volume)
			}
		}
	}

	/// Same as `prewarm(tracks:)` but reports back on the main queue once every
	/// pending track has been created — used by PadsView to gate pad visibility
	/// so the first tap never blocks on file I/O.
	func prewarm(trackNames: [String], volume: Float, completion: (() -> Void)? = nil) {
		let pending = trackNames.filter { voicesByTrack[$0] == nil }

		guard !pending.isEmpty else {
			DispatchQueue.main.async { completion?() }
			return
		}

		let group = DispatchGroup()
		for trackName in pending {
			group.enter()
			DispatchQueue.main.async { [weak self] in
				if let self, self.voicesByTrack[trackName] == nil {
					_ = self.player(for: trackName, volume: volume)
				}
				group.leave()
			}
		}

		group.notify(queue: .main) { completion?() }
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
		usageTimestamps.removeAll()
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
