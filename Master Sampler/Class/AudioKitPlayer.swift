//
//  AudioKitPlayer.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 6/07/25.
//

import AudioKit
import AVFoundation

/// A single reusable "voice" — one AVAudioUnitSampler, attached to the
/// mixer once and kept attached for as long as the app runs.
///
/// iOS 26 fix: this used to be a one-shot object — created, connected,
/// eventually `.destroy()`ed and thrown away, with a brand-new instance
/// (and a brand-new `AVAudioUnitSampler`) built the next time that sound
/// (or whatever sound reused its pool slot) was needed. Two things about
/// that lifecycle were fragile and, on iOS 26 specifically, went silent
/// instead of erroring:
///
/// 1. The sample file used to be loaded into `sampler` *before* the node
///    was ever attached to the engine (attaching only happened afterwards,
///    via `AudioKitEngineManager.connect`). Loading data into a
///    freestanding, unattached `AVAudioUnitSampler` is exactly the
///    ordering Apple's own guidance says to avoid — the Audio Unit isn't
///    actually hosted yet. iOS 16/17 tolerated it; iOS 26 apparently
///    doesn't: the node ends up attached and "connected" with no thrown
///    error anywhere, but produces no audio.
/// 2. Every eviction/recreate cycle meant another `removeInput` followed
///    later by another `addInput` on a mixer attached to a *running*
///    engine — dynamic graph churn that's independently fragile in
///    AVAudioEngine.
///
/// This class now attaches to the mixer exactly once, in `init()`, before
/// anything is ever loaded into it, and `reload(trackName:volume:)` swaps
/// what an already-hosted sampler plays without ever detaching/reattaching
/// the node. `AudioKitPlayerPool` reuses instances of this class instead
/// of destroying and recreating them.
final class AudioKitPlayer {
	private let sampler = AppleSampler()
	private var noteRepeatTimer: Timer?

	private(set) var trackName: String = ""
	var volume: Float = 0.5 {
		didSet { sampler.volume = AUValue(volume * 0.999) }
	}

	var noteRepeatInterval: TimeInterval = 0.045

	/// Attaches this voice to the mixer immediately. Nothing is loaded
	/// yet — call `reload(trackName:volume:)` right after creating one.
	init() {
		AudioKitAudioSessionManager.shared // Configure session once
		AudioKitEngineManager.shared.connect(node: sampler)
	}

	/// Repurposes this already-attached voice to play a different sample.
	/// Never touches the mixer's connections — only what the already
	/// hosted `AVAudioUnitSampler` has loaded.
	func reload(trackName: String, volume: Float) {
		stopNoteRepeat()
		self.trackName = trackName
		self.volume = volume
		do {
			try sampler.loadAudioFile(loadAudioFile(named: trackName))
			sampler.volume = AUValue(volume * 0.999)
		} catch {
			print("❌ Failed to load \(trackName): \(error)")
		}
	}

	private func loadAudioFile(named name: String) throws -> AVAudioFile {
		if let url = Bundle.main.url(forResource: name, withExtension: "mp3") {
			return try AVAudioFile(forReading: url)
		} else {
			print("⚠️ Missing file: \(name).mp3 — fallback to dv14_kick_1")
			guard let fallback = Bundle.main.url(forResource: "dv14_kick_1", withExtension: "mp3") else {
				fatalError("❌ Fallback file missing!")
			}
			return try AVAudioFile(forReading: fallback)
		}
	}

	func play() {
		do {
			try sampler.play(noteNumber: 60, velocity: 127, channel: 0)
		} catch {
			print("❌ Sampler play failed: \(error)")
		}
	}

	func startNoteRepeat(interval: TimeInterval? = nil) {
		stopNoteRepeat()
		let interval = interval ?? noteRepeatInterval
		noteRepeatTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
			self?.play()
		}
		RunLoop.current.add(noteRepeatTimer!, forMode: .common)
	}

	func stopNoteRepeat() {
		noteRepeatTimer?.invalidate()
		noteRepeatTimer = nil
	}

	/// True teardown — disconnects from the mixer. The pool no longer
	/// calls this during normal eviction (that's the whole point of the
	/// reload-based design above); kept only in case a voice ever needs
	/// to be permanently removed.
	func destroy() {
		stopNoteRepeat()
		AudioKitEngineManager.shared.disconnect(node: sampler)
	}
}
