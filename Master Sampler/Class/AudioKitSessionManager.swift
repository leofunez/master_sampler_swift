//
//  AudioKitSessionManager.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 14/07/25.
//

import AVFoundation

final class AudioKitAudioSessionManager {
	static let shared = AudioKitAudioSessionManager()
	
	private init() {
		configureAudioSession()
	}
	
	private func configureAudioSession() {
		let session = AVAudioSession.sharedInstance()
		
		do {
			try session.setCategory(
				.playback, // Use .playback to ignore mute switch
				mode: .default,
				options: [.mixWithOthers] // Avoid ducking Spotify
			)
			try session.setPreferredSampleRate(44100)
			// 0.75 ms was too aggressive for iOS 20 power scheduling (stutters on
			// iPhone 17/ProMotion) and wasteful on iPhone X. 5 ms keeps low latency
			// while being kinder to the CPU wakeup rate.
			try session.setPreferredIOBufferDuration(0.005)
			try session.setActive(true, options: [.notifyOthersOnDeactivation])
			
			print("🎧 Audio session configured successfully")
		} catch {
			print("❌ Audio session setup failed: \(error)")
		}
	}
}
