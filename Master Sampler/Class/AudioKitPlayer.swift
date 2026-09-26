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

	var volume: Float = 0.5

	var noteRepeatInterval: TimeInterval = 0.035 // 0.035 - 0.045 - 0.055

	private static let neutralSamplerVolume: AUValue = 0.999

	init() {
		AudioKitAudioSessionManager.shared // Configure session once
		AudioKitEngineManager.shared.connect(node: sampler)
		sampler.volume = Self.neutralSamplerVolume
	}

	func reload(trackName: String, volume: Float) {
		stopNoteRepeat()
		self.trackName = trackName
		self.volume = volume
		do {
			try sampler.loadAudioFile(loadAudioFile(named: trackName))
			sampler.volume = Self.neutralSamplerVolume
			primeAfterLoad()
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

	private func primeAfterLoad() {
		do {
			try sampler.play(noteNumber: 60, velocity: 1, channel: 0)
			try sampler.stop(noteNumber: 60, channel: 0)
		} catch {
			// Best-effort: if priming itself fails, the real play() call
			// is simply left subject to the original quirk — not fatal.
		}
	}

	private func velocityFromVolume() -> UInt8 {
		let clamped = min(max(volume, 0), 1)
		return UInt8(max(1, (clamped * 127).rounded()))
	}

	func play() {
		do {
			try sampler.play(noteNumber: 60, velocity: velocityFromVolume(), channel: 0)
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

	func destroy() {
		stopNoteRepeat()
		AudioKitEngineManager.shared.disconnect(node: sampler)
	}
}
