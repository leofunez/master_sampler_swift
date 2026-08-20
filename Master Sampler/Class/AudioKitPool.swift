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

	private init() {}

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	private var effectiveCap: Int { isTablet ? 120 : 60 }

	func player(for trackName: String, volume: Float) -> AudioKitPlayer {
		lock.lock()
		defer { lock.unlock() }

		if let existing = voicesByTrack[trackName] {
			usageTimestamps[trackName] = Date()
			existing.volume = volume
			return existing
		}

		if voicesByTrack.count >= effectiveCap {
			return reuseLeastRecentlyUsedVoice(for: trackName, volume: volume)
		}

		// Still room to grow: attach a brand-new voice. This only runs
		// while warming up the pool, never on a steady-state cache miss
		// once capacity is reached.
		let voice = AudioKitPlayer()
		voice.reload(trackName: trackName, volume: volume)
		voicesByTrack[trackName] = voice
		usageTimestamps[trackName] = Date()
		return voice
	}

	private func reuseLeastRecentlyUsedVoice(for trackName: String, volume: Float) -> AudioKitPlayer {
		guard let oldest = usageTimestamps.min(by: { $0.value < $1.value }) else {
			// Shouldn't happen once count >= cap, but don't leave the
			// caller without a voice if it somehow does.
			let voice = AudioKitPlayer()
			voice.reload(trackName: trackName, volume: volume)
			voicesByTrack[trackName] = voice
			usageTimestamps[trackName] = Date()
			return voice
		}

		let oldKey = oldest.key
		let voice = voicesByTrack.removeValue(forKey: oldKey)!
		usageTimestamps.removeValue(forKey: oldKey)

		print("🧹 Reassigned voice: '\(oldKey)' → '\(trackName)'")

		voice.reload(trackName: trackName, volume: volume)
		voicesByTrack[trackName] = voice
		usageTimestamps[trackName] = Date()
		return voice
	}
}
