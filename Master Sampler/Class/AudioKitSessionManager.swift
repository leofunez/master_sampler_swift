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
	
	// Tracks whether Bluetooth A2DP/LE is the active output route.
	// When Bluetooth is active, we use a slightly larger IO buffer
	// (15 ms vs 5 ms) to prevent underruns caused by Bluetooth codec
	// buffering. The 10 ms difference is imperceptible to humans but
	// significantly improves stability on wireless audio.
	private var isBluetoothActive: Bool = false
	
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
				options: [
					.mixWithOthers, // Avoid ducking Spotify
					.allowBluetooth, // Allow Bluetooth audio output
					.allowBluetoothA2DP, // High-quality stereo A2DP profile for Bluetooth speakers/headphones
				]
			)
			// 48 kHz matches most USB-C audio interfaces natively, avoiding
			// hardware sample-rate conversion that adds latency and can
			// degrade quality on external speakers.
			try session.setPreferredSampleRate(48000)
			// Configure IO buffer duration based on active route.
			// Bluetooth needs a slightly larger buffer to prevent underruns.
			configureIOBufferDuration()
			try session.setActive(true, options: [.notifyOthersOnDeactivation])
			
			print("🎧 Audio session configured successfully")
			print("🎧 Sample rate: \(session.sampleRate) Hz")
			print("🎧 IO buffer duration: \(session.ioBufferDuration) s")
			print("🎧 Bluetooth active: \(isBluetoothActive)")
		} catch {
			print("❌ Audio session setup failed: \(error)")
		}
	}
	
	// MARK: - IO Buffer Duration (Bluetooth-aware)
	
	/// Sets the audio session IO buffer duration based on whether Bluetooth
	// is the active output. Bluetooth A2DP needs a larger buffer to absorb
	// codec jitter without underruns; wired/built-in can use the minimum.
	private func configureIOBufferDuration() {
		let targetDuration: TimeInterval = isBluetoothActive ? 0.015 : 0.005
		do {
			try session.setPreferredIOBufferDuration(targetDuration)
		} catch {
			print("❌ Failed to set IO buffer duration: \(error)")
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
			let prevRoute = previousRoute as? AVAudioSessionRouteDescription
			let isBT = prevRoute?.outputs.contains(where: { $0.portType == .bluetoothA2DP || $0.portType == .bluetoothLE }) ?? false
			if isBT {
				isBluetoothActive = true
				print("📡 Audio route changed: Bluetooth device connected")
				print("📡 Sample rate: \(session.sampleRate) Hz")
				print("📡 IO buffer duration: \(session.ioBufferDuration) s")
			} else {
				isBluetoothActive = false
				print("🔌 Audio route changed: new device available (USB-C / external speakers connected)")
			}
			configureIOBufferDuration()
			AudioKitPlayerPool.shared.setGlobalVolume(AudioKitPlayerPool.shared.globalVolume)
		case .oldDeviceUnavailable:
			if let previousRoute = previousRoute as? AVAudioSessionRouteDescription {
				if previousRoute.outputs.contains(where: { $0.portType == .bluetoothA2DP || $0.portType == .bluetoothLE }) {
					isBluetoothActive = false
					print("📡 Audio route changed: Bluetooth device disconnected")
				} else if previousRoute.outputs.contains(where: { $0.portType == .usbAudio }) {
					isBluetoothActive = false
					print("🔌 Audio route changed: USB-C / external speakers disconnected")
				} else {
					print("🔌 Audio route changed: output device removed")
				}
			} else {
				print("🔌 Audio route changed: output device removed")
			}
			configureIOBufferDuration()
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
