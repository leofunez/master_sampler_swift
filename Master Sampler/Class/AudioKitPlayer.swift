//
//  AudioKitPlayer.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 6/07/25.
//

import AudioKit
import AVFoundation

/*
class AudioKitPlayer {
	private let sampler = AppleSampler()
	private var noteRepeatTimer: Timer?
	
	var trackName: String = "dd14_kick_1"
	var volume: Float = 0.5 {
		didSet {
			sampler.volume = AUValue(
				volume * 5.0
			)
		}
	}
	
	var noteRepeatInterval: TimeInterval = 0.045
	
	// MARK: - Init
	init(trackName: String, volume: Float = 0.5) {
		self.volume = volume
		self.trackName = trackName
		//setupAudioSession()
		
		do {
			try sampler.loadAudioFile(loadAudioFile(named: trackName))
			sampler.volume = AUValue(volume * 5.0)
			
			// ✅ Register the sampler with the shared AudioKit engine
			AudioEngineManager.shared.add(node: sampler)
		} catch {
			print("❌ Failed to load audio file for \(trackName): \(error)")
		}
	}
	
	// MARK: - Audio Session Setup
	/*
	private func setupAudioSession() {
		let session = AVAudioSession.sharedInstance()
		do {
			try session.setCategory(.playback, mode: .default, options: [.mixWithOthers, .duckOthers])
			try session.setPreferredSampleRate(48000)
			try session.setPreferredIOBufferDuration(0.00075)
			try session.setActive(true, options: [.notifyOthersOnDeactivation])
		} catch {
			print("❌ Failed to configure AVAudioSession: \(error)")
		}
	}
	*/
	
	// MARK: - Audio File Loader
	private func loadAudioFile(named name: String) throws -> AVAudioFile {
		if let url = Bundle.main.url(forResource: name, withExtension: "mp3") {
			return try AVAudioFile(forReading: url)
		} else {
			print("⚠️ Could not find \(name).mp3, falling back to dd14_kick_1.mp3")
			guard let fallbackURL = Bundle.main.url(forResource: "dd14_kick_1", withExtension: "mp3") else {
				fatalError("❌ Could not find default file dd14_kick_1.mp3 in bundle.")
			}
			return try AVAudioFile(forReading: fallbackURL)
		}
	}
	
	// MARK: - Play
	func play() {
		do {
			try sampler.play(noteNumber: 60, velocity: 127, channel: 0)
		} catch {
			print("❌ Error triggering sampler: \(error)")
		}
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
	
	// MARK: - Node Access
	func getNode() -> Node {
		return sampler
	}
}
*/

class AudioKitPlayer {
	private let sampler = AppleSampler()
	private var noteRepeatTimer: Timer?
	
	var trackName: String
	var volume: Float = 0.5 {
		didSet {
			sampler.volume = AUValue(volume)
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
			sampler.volume = AUValue(volume)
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
