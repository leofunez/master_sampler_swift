//
//  AudioKitPreviewPool.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 21/12/26.
//

import Foundation

/// Bounded LRU pool (max 10 tracks, 1 voice each) for sound-list previews
/// in MakerAddView. Separate from the pad pool so previewing hundreds of
/// sounds never evicts pad-bank voices. Cold tracks load async and play on
/// completion — a first tap on an unloaded row always sounds (once loaded)
/// instead of the load-then-play miss that needed a second tap.
final class AudioKitPreviewPool {
	static let shared = AudioKitPreviewPool()

	private let capacity = 10
	private var voicesByTrack: [String: AudioKitPlayer] = [:]
	private var lastUsedTick: [String: UInt64] = [:]
	private var tick: UInt64 = 0
	private var inFlight: Set<String> = []
	private var pendingPlay: Set<String> = []

	private let lock = NSLock()

	/// Serial queue that hops load work to main (voice creation must stay on
	/// the main thread, matching AudioKitPlayerPool.prewarm).
	private static let loadQueue = DispatchQueue(
		label: "com.mastersampler.previewload",
		qos: .userInitiated
	)

	private init() {}

	/// Warm a track without playing it (called when a list row appears).
	func preload(trackName: String, volume: Float) {
		lock.lock()
		if voicesByTrack[trackName] != nil {
			markUsedLocked(trackName)
			lock.unlock()
			return
		}
		let alreadyLoading = inFlight.contains(trackName)
		if !alreadyLoading { inFlight.insert(trackName) }
		lock.unlock()

		guard !alreadyLoading else { return }
		load(trackName: trackName, volume: volume)
	}

	/// Play a preview, stopping any other preview (monophonic audition).
	/// Cold tracks load async and play on completion.
	func play(trackName: String, volume: Float) {
		lock.lock()
		if let voice = voicesByTrack[trackName] {
			markUsedLocked(trackName)
			let others = voicesByTrack.filter { $0.key != trackName }.values
			lock.unlock()

			others.forEach { $0.stopNote() }
			voice.play()
			return
		}
		let alreadyLoading = inFlight.contains(trackName)
		if !alreadyLoading { inFlight.insert(trackName) }
		pendingPlay.insert(trackName)
		lock.unlock()

		guard !alreadyLoading else { return }
		load(trackName: trackName, volume: volume)
	}

	private func load(trackName: String, volume: Float) {
		Self.loadQueue.async { [weak self] in
			DispatchQueue.main.async {
				guard let self else { return }

				let voice = AudioKitPlayer()
				let loaded = voice.reload(
					trackName: trackName,
					volume: volume,
					masterVolume: AudioKitPlayerPool.shared.globalVolume
				)

				self.lock.lock()
				self.inFlight.remove(trackName)
				var evicted: [AudioKitPlayer] = []
				if loaded {
					self.voicesByTrack[trackName] = voice
					self.markUsedLocked(trackName)
					evicted = self.evictIfNeededLocked(excluding: trackName)
				} else {
					voice.destroy()
					self.pendingPlay.remove(trackName)
				}
				let shouldPlay = loaded && self.pendingPlay.contains(trackName)
				if shouldPlay { self.pendingPlay.remove(trackName) }
				let others: [AudioKitPlayer] = shouldPlay
					? Array(self.voicesByTrack.filter { $0.key != trackName }.values)
					: []
				self.lock.unlock()

				evicted.forEach {
					$0.stopNote()
					$0.destroy()
				}

				guard loaded, shouldPlay else { return }
				others.forEach { $0.stopNote() }
				voice.play()
			}
		}
	}

	/// Removes least-recently-used tracks (excluding `trackName`) until within
	/// capacity. Caller must hold `lock`; destroy the result after unlocking.
	private func evictIfNeededLocked(excluding trackName: String) -> [AudioKitPlayer] {
		var evicted: [AudioKitPlayer] = []
		while voicesByTrack.count > capacity,
			  let oldest = lastUsedTick.filter({ $0.key != trackName }).min(by: { $0.value < $1.value })?.key,
			  let voice = voicesByTrack.removeValue(forKey: oldest) {
			lastUsedTick.removeValue(forKey: oldest)
			pendingPlay.remove(oldest)
			print("🧹 Preview pool evicted '\(oldest)'")
			evicted.append(voice)
		}
		return evicted
	}

	private func markUsedLocked(_ trackName: String) {
		tick &+= 1
		lastUsedTick[trackName] = tick
	}
}
