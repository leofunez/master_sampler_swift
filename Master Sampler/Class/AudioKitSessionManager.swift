//
//  AudioKitSessionManager.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 14/07/25.
//

import AVFoundation

final class AudioKitAudioSessionManager {
	static let shared = AudioKitAudioSessionManager()
	
	private let session = AVAudioSession.sharedInstance()
	
	private init() {
		configureAudioSession()
		observeRouteChanges()
		observeInterruptions()
	}
	
	private func configureAudioSession() {
		do {
			try session.setCategory(
				.playback, // Use .playback to ignore mute switch
				mode: .default,
				options: [.mixWithOthers] // Avoid ducking Spotify
			)
			// 48 kHz matches most USB-C audio interfaces natively, avoiding
			// hardware sample-rate conversion that adds latency and can
			// degrade quality on external speakers.
			try session.setPreferredSampleRate(48000)
			// 5 ms keeps low latency while being kinder to the CPU wakeup rate.
			try session.setPreferredIOBufferDuration(0.005)
			try session.setActive(true, options: [.notifyOthersOnDeactivation])
			
			print("🎧 Audio session configured successfully")
			print("🎧 Sample rate: \(session.sampleRate) Hz")
			print("🎧 IO buffer duration: \(session.ioBufferDuration) s")
		} catch {
			print("❌ Audio session setup failed: \(error)")
		}
	}
	
	// MARK: - Route changes (USB-C / external speakers)
	
	private func observeRouteChanges() {
		NotificationCenter.default.addObserver(
			forName: AVAudioSession.routeChangeNotification,
			object: session,
			queue: .main
		) { [weak self] notification in
			self?.handleRouteChange(notification)
		}
	}
	
	private func handleRouteChange(_ notification: Notification) {
		guard let reasonValue = notification.userInfo?[AVAudioSessionRouteChangeReasonKey]
			as? AVAudioSession.RouteChangeReason else { return }
		
		let previousRoute = notification.userInfo?[AVAudioSessionRouteChangePreviousRouteKey]
		
		switch reasonValue {
		case .newDeviceAvailable:
			print("🔌 Audio route changed: new device available (USB-C / external speakers connected)")
			AudioKitPlayerPool.shared.setGlobalVolume(AudioKitPlayerPool.shared.globalVolume)
		case .oldDeviceUnavailable:
			if let previousRoute = previousRoute as? AVAudioSessionRouteDescription,
			   previousRoute.outputs.contains(where: { $0.portType == .usbAudio }) {
				print("🔌 Audio route changed: USB-C / external speakers disconnected")
			} else {
				print("🔌 Audio route changed: output device removed")
			}
		case .wakeFromSleep:
			print("🔌 Audio route changed: wake from sleep")
		case .noSuitableRouteForCategory:
			print("⚠️ Audio route changed: no suitable route for category")
		default:
			break
		}
	}
	
	// MARK: - Audio interruptions (calls, alarms, etc.)
	
	private func observeInterruptions() {
		NotificationCenter.default.addObserver(
			forName: AVAudioSession.interruptionNotification,
			object: session,
			queue: .main
		) { [weak self] notification in
			self?.handleInterruption(notification)
		}
	}
	
	private func handleInterruption(_ notification: Notification) {
		guard let typeValue = notification.userInfo?[AVAudioSessionInterruptionTypeKey]
			as? AVAudioSession.InterruptionType else { return }
		
		switch typeValue {
		case .began:
			print("🔇 Audio interruption began")
			AudioKitPlayerPool.shared.stopAllNoteRepeats()
		case .ended:
			guard let optionsValue = notification.userInfo?[AVAudioSessionInterruptionOptionKey]
				as? AVAudioSession.InterruptionOptions else { return }
			if optionsValue.contains(.shouldResume) {
				print("🔊 Audio interruption ended, resuming")
			} else {
				print("🔇 Audio interruption ended, not resuming")
			}
		default:
			break
		}
	}
}
