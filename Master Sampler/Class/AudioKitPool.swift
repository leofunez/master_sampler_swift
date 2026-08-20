//
//  AudioKitPool.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 8/07/25.
//

import Foundation
import UIKit

/// A capped pool of reusable `AudioKitPlayer` voices, keyed by track name.
///
/// iOS 26 fix: this used to destroy (detach from the mixer) the
/// least-recently-used player and build a brand-new one — a new
/// `AppleSampler`, freshly attached — every time a new sound was requested
/// past the pool's capacity. That dynamic attach/detach churn on a
/// continuously-running `AVAudioEngine`, combined with `AudioKitPlayer`
/// previously loading its sample before being attached, is what went
/// silent specifically on iOS 26 (no thrown error anywhere — the node just
/// stopped producing audio after being reconnected). See the project's
/// "iOS 26 audio pool eviction bug" write-up for the full analysis.
///
/// The fix here is architectural: once a voice is attached to the mixer it
/// stays attached for the rest of the app's lifetime. "Eviction" no longer
/// tears a node down — it reassigns the least-recently-used voice to a new
/// track via `AudioKitPlayer.reload(trackName:volume:)`, which only swaps
/// what the already-hosted `AVAudioUnitSampler` has loaded. The mixer's
/// graph topology is only ever mutated while the pool is still growing
/// toward its cap, never afterwards.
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

	/// Repurposes the least-recently-used voice for a new track instead of
	/// destroying/recreating a node. This is the whole point of the
	/// redesign: the mixer connection this voice already has is left
	/// completely alone.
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
