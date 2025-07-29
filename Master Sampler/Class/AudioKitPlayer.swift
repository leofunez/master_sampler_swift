//
//  AudioKitPlayer.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 6/07/25.
//

import AudioKit
import AVFoundation

class AudioKitPlayer {
	private let sampler = AppleSampler()
	private var noteRepeatTimer: Timer?
	
	var trackName: String
	var volume: Float = 0.5 {
		didSet {
			//sampler.volume = AUValue(volume)
			sampler.volume = AUValue(volume * 0.999)
		}
	}
	
	var noteRepeatInterval: TimeInterval = 0.045
	
	init(trackName: String, volume: Float) {
		self.trackName = trackName
		self.volume = volume
		AudioKitAudioSessionManager.shared // Configure session once

		setup()
	}
	
	private func setup() {
		do {
			try sampler.loadAudioFile(loadAudioFile(named: trackName))
			//sampler.volume = volume
			sampler.volume = AUValue(volume * 0.999)
			AudioKitEngineManager.shared.connect(node: sampler)
		} catch {
			print("❌ Failed to load \(trackName): \(error)")
		}
	}
	
	private func loadAudioFile(named name: String) throws -> AVAudioFile {
		if let url = Bundle.main.url(forResource: name, withExtension: "mp3") {
			return try AVAudioFile(forReading: url)
		} else {
			print("⚠️ Missing file: \(name).mp3 — fallback to dd14_kick_1")
			guard let fallback = Bundle.main.url(forResource: "dd14_kick_1", withExtension: "mp3") else {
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
	
	func destroy() {
		stopNoteRepeat()
		AudioKitEngineManager.shared.disconnect(node: sampler)
	}
}
