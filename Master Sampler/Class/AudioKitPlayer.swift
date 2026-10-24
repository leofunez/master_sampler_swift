//
//  AudioKitPlayer.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 6/07/25.
//

import AudioKit
import AVFoundation

final class AudioKitPlayer {
	private let sampler = AppleSampler()
	private var noteRepeatTimer: Timer?

	private(set) var trackName: String = ""

	// Per-sound base from JSON/pad, vs. effective after master multiplier.
	// `volume` is what `play()` uses; pool keeps it as base * master.
	var baseVolume: Float = 0.5
	var volume: Float = 0.5

	var noteRepeatInterval: TimeInterval = 0.055

	private static let neutralSamplerVolume: AUValue = 0.999

	// Pre-computed MIDI velocity — updated only when volume changes,
	// never recomputed on the tap path.
	private var cachedVelocity: UInt8 = 64

	init() {
		AudioKitAudioSessionManager.shared // Configure session once
		AudioKitEngineManager.shared.connect(node: sampler)
		sampler.volume = Self.neutralSamplerVolume
	}

	func reload(trackName: String, volume: Float, masterVolume: Float = 1.0) {
		stopNoteRepeat()

		self.trackName = trackName
		self.baseVolume = volume
		self.volume = baseVolume * masterVolume
		cachedVelocity = Self.computeVelocity(self.volume)

		do {
			try sampler.loadAudioFile(loadAudioFile(named: trackName))
			sampler.volume = Self.neutralSamplerVolume
			primeAfterLoad()
		} catch {
			print("❌ Failed to load \(trackName): \(error)")
		}
	}

	private func loadAudioFile(named name: String) throws -> AVAudioFile {
		if let url = Bundle.main.url(forResource: name, withExtension: "wav") {
			return try AVAudioFile(forReading: url)
		} else {
			print("⚠️ Missing file: \(name).wav — fallback to dv14_kick_1")
			guard let fallback = Bundle.main.url(forResource: "dv14_kick_1", withExtension: "wav") else {
				fatalError("❌ Fallback file missing!")
			}
			return try AVAudioFile(forReading: fallback)
		}
	}

	private func primeAfterLoad() {
		do {
			try sampler.play(noteNumber: 60, velocity: 1, channel: 0)
			try sampler.stop(noteNumber: 60, channel: 0)
		} catch {
			// Best-effort: if priming itself fails, the real play() call
			// is simply left subject to the original quirk — not fatal.
		}
	}

	private static func computeVelocity(_ vol: Float) -> UInt8 {
		let clamped = min(max(vol, 0), 1)
		return UInt8(max(1, (clamped * 127).rounded()))
	}

	func applyMaster(_ master: Float) {
		volume = baseVolume * min(max(master, 0), 1)
		cachedVelocity = Self.computeVelocity(volume)
	}

	// Hot path: one sampler call, no allocation, no recomputation.
	func play() {
		try? sampler.play(noteNumber: 60, velocity: cachedVelocity, channel: 0)
	}

	func startNoteRepeat(interval: TimeInterval? = nil) {
		stopNoteRepeat()

		let interval = interval ?? noteRepeatInterval
		let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
			self?.play()
		}

		RunLoop.current.add(timer, forMode: .common)

		noteRepeatTimer = timer
	}

	func stopNoteRepeat() {
		noteRepeatTimer?.invalidate()
		noteRepeatTimer = nil
	}

	func stopNote() {
		do {
			try sampler.stop(noteNumber: 60, channel: 0)
		} catch {
			// Best-effort release of a one-shot keep-alive voice.
		}
	}

	func destroy() {
		stopNoteRepeat()
		AudioKitEngineManager.shared.disconnect(node: sampler)
	}
}
