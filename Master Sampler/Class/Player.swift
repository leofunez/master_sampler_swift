//
//  Player.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 24/04/25.
//

import AVFoundation

/*
class Player__ {
	// MARK: - Properties
	private var player: AVAudioPlayer?
	private let soundURL: URL
	private let audioSession = AVAudioSession.sharedInstance()

	// Configuration struct for better organization and performance
	struct Configuration {
		let sampleRate: Double
		let ioBufferDuration: TimeInterval
		let category: AVAudioSession.Category
		let mode: AVAudioSession.Mode
		let options: AVAudioSession.CategoryOptions

		// Predefined configurations for different use cases
		static let lowLatency = Configuration(
			sampleRate: 48000,
			ioBufferDuration: 0.002,
			category: .playback,
			mode: .default,
			options: [.mixWithOthers]
		)

		static let highQuality = Configuration(
			sampleRate: 96000,
			ioBufferDuration: 0.004,
			category: .playback,
			mode: .default,
			options: [.mixWithOthers, .allowBluetooth, .allowAirPlay]
		)
	}

	// MARK: - Public Properties
	var trackName: String
	var volume: Float {
		didSet {
			player?.volume = volume
		}
	}

	// MARK: - Initialization
	init(trackName: String, volume: Float = 0.5, configuration: Configuration = .lowLatency) {
		self.trackName = trackName
		self.volume = volume

		// Load sound
		guard let url = Bundle.main.url(forResource: trackName, withExtension: "mp3") else {
			fatalError("❌ Could not find audio file \(trackName).mp3 in bundle.")
		}
		self.soundURL = url

		setupPlayer()
		setupAudioSession(configuration: configuration)
	}

	// MARK: - Private Setup Methods
	private func setupPlayer() {
		do {
			// Create player with optimized settings
			player = try AVAudioPlayer(contentsOf: soundURL)
			player?.volume = volume
			player?.isMeteringEnabled = true
			player?.prepareToPlay()

			// Set number of loops to 0 for better performance
			player?.numberOfLoops = 0

			// Enable rate adjustment for better playback control
			player?.enableRate = true
			player?.rate = 1.0
		} catch {
			print("❌ Failed to initialize player for \(trackName): \(error)")
		}
	}

	private func setupAudioSession(configuration: Configuration) {
		do {
			// Configure audio session with provided settings
			try audioSession.setCategory(
				configuration.category,
				mode: configuration.mode,
				options: configuration.options
			)

			// Set sample rate and buffer duration for optimal performance
			try audioSession.setPreferredSampleRate(configuration.sampleRate)
			try audioSession.setPreferredIOBufferDuration(configuration.ioBufferDuration)

			// Activate session with optimized options
			try audioSession.setActive(true, options: [.notifyOthersOnDeactivation])

			print(
				"✅ Audio session configured successfully with sample rate: \(configuration.sampleRate)Hz"
			)
		} catch {
			print("❌ Failed to configure AVAudioSession: \(error)")
		}
	}

	// MARK: - Public Methods
	func play() {
		guard let player = player else {
			print("❌ Player not initialized.")
			return
		}

		// Ensure audio session is active
		do {
			try audioSession.setActive(true)
		} catch {
			print("❌ Failed to activate audio session: \(error)")
			return
		}

		// Optimize playback
		if player.isPlaying {
			player.currentTime = 0
		}

		// Start playback
		player.play()
	}

	func stop() {
		player?.stop()
		player?.currentTime = 0
	}

	func pause() {
		player?.pause()
	}

	func changeVolume(to vol: Float) {
		volume = max(0, min(1, vol))  // Clamp volume between 0 and 1
		player?.volume = volume
	}

	// MARK: - Cleanup
	deinit {
		stop()
		do {
			try audioSession.setActive(false)
		} catch {
			print("❌ Failed to deactivate audio session: \(error)")
		}
	}
}
*/

class Player {
	private var player: AVAudioPlayer?
	private let soundURL: URL
	private var noteRepeatTimer: Timer?
	
	var trackName: String = "dd14_kick_1"
	var volume: Float = 0.5
	
	// Default to 1/64 note at 120 BPM = 0.03125s
	var noteRepeatInterval: TimeInterval = 0.056

	init(trackName: String, volume: Float = 0.5) {
		self.volume = volume
		
		if let url = Bundle.main.url(forResource: trackName, withExtension: "mp3") {
			self.trackName = trackName
			self.soundURL = url
		} else {
			print("⚠️ Could not find \(trackName).mp3, falling back to dd14_kick_1.mp3")
			self.trackName = "dd14_kick_1"
			guard let fallbackURL = Bundle.main.url(forResource: "dd14_kick_1", withExtension: "mp3") else {
				fatalError("❌ Could not find default audio file dd14_kick_1.mp3 in bundle.")
			}
			self.soundURL = fallbackURL
		}
		
		setupPlayer()
		setupAudioSession()
	}
	
	private func setupPlayer() {
		do {
			player = try AVAudioPlayer(contentsOf: soundURL)
			player?.volume = volume
			player?.prepareToPlay()
		} catch {
			print("❌ Failed to initialize player for \(trackName): \(error)")
		}
	}
	
	private func setupAudioSession() {
		let session = AVAudioSession.sharedInstance()
		
		do {
			try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
			try session.setPreferredIOBufferDuration(0.002) // 0.004

			// Set sample rate and buffer duration for optimal performance
			try session.setPreferredSampleRate(48000) // 96000
			// Activate session with optimized options
			try session.setActive(true, options: [.notifyOthersOnDeactivation])
			//try session.setActive(true, options: [])
		} catch {
			print("❌ Failed to configure AVAudioSession: \(error)")
		}
	}
	
	func play() {
		guard let player = player else {
			print("❌ Player not initialized.")
			return
		}
		
		if player.isPlaying {
			player.stop()
			player.currentTime = 0
		}
		
		player.play()
	}

	// MARK: - Note Repeat
	func startNoteRepeat(interval: TimeInterval? = nil) {
		stopNoteRepeat() // prevent duplicate timers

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


