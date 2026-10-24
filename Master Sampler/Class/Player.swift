//
//  Player.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 24/04/25.
//

import AVFoundation

class Player {
	private let engine = AVAudioEngine()
	private let playerNode = AVAudioPlayerNode()
	private var audioBuffer: AVAudioPCMBuffer?
	private var noteRepeatTimer: Timer?

	var trackName: String = "dv14_kick_1"
	private var soundURL: URL
	var volume: Float = 0.5 {
		didSet {
			engine.mainMixerNode.outputVolume = volume
		}
	}

	// Default to 1/64 note at 120 BPM = 0.03125s
	var noteRepeatInterval: TimeInterval = 0.056

	// MARK: - Init
	init(trackName: String, volume: Float = 0.5) {
		self.volume = volume

		if let url = Bundle.main.url(forResource: trackName, withExtension: "wav") {
			self.trackName = trackName
			self.soundURL = url
		} else {
			print("⚠️ Could not find \(trackName).wav, falling back to dv14_kick_1.wav")
			self.trackName = "dv14_kick_1"
			guard let fallbackURL = Bundle.main.url(forResource: "dv14_kick_1", withExtension: "wav") else {
				fatalError("❌ Could not find default audio file dv14_kick_1.wav in bundle.")
			}
			self.soundURL = fallbackURL
		}

		setupAudioSession()
		setupEngine()
	}

	// MARK: - Audio Engine Setup
	private func setupEngine() {
		do {
			let audioFile = try AVAudioFile(forReading: soundURL)
			let format = audioFile.processingFormat
			let frameCount = AVAudioFrameCount(audioFile.length)

			audioBuffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)
			try audioFile.read(into: audioBuffer!)

			engine.attach(playerNode)
			engine.connect(playerNode, to: engine.mainMixerNode, format: format)

			engine.mainMixerNode.outputVolume = volume
			try engine.start()
		} catch {
			print("❌ Failed to set up AVAudioEngine for \(trackName): \(error)")
		}
	}

	// MARK: - Audio Session
	private func setupAudioSession() {
		let session = AVAudioSession.sharedInstance()

		do {
			try session.setCategory(.playback, mode: .default, options: [.mixWithOthers, .duckOthers])
			try session.setPreferredSampleRate(48000) // or 44100 for compatibility
			try session.setPreferredIOBufferDuration(0.00075) // smaller buffer = lower latency
			try session.setActive(true, options: [.notifyOthersOnDeactivation])
		} catch {
			print("❌ Failed to configure AVAudioSession: \(error)")
		}
	}

	// MARK: - Play
	func play() {
		guard let buffer = audioBuffer else {
			print("❌ Audio buffer not available for \(trackName)")
			return
		}

		if playerNode.isPlaying {
			playerNode.stop()
		}

		playerNode.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
		playerNode.play()
	}

	// MARK: - Note Repeat
	func startNoteRepeat(interval: TimeInterval? = nil) {
		stopNoteRepeat()

		let repeatInterval = interval ?? noteRepeatInterval

		noteRepeatTimer = Timer.scheduledTimer(withTimeInterval: repeatInterval, repeats: true) { [weak self] _ in
			self?.play()
		}
		RunLoop.current.add(noteRepeatTimer!, forMode: .common)
	}

	func stopNoteRepeat() {
		noteRepeatTimer?.invalidate()
		noteRepeatTimer = nil
	}
}
