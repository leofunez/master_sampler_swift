//
//  CounterPad.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 24/04/25.
//

import SwiftUI
import AVFoundation

struct CounterPad: View {
	var padSize: CGFloat
	var padDevice: DeviceModel = .dd14
	var padVolume: Int = 4

	@State private var counter: Int = 1
	@State private var audioPlayer: AVAudioPlayer?
	@State private var isPressed: Bool = false
	
	let colorRegular = AppColors.GREEN
	let colorLight = AppColors.GREEN_LIGHT
	let colorDark = AppColors.GREEN_DARK
	let colorText = AppColors.DARK
	
	let counterText:  [String: String] = [
		"1": "One",
		"2": "Two",
		"3": "Three",
		"4": "Four"
	]
	
	// MARK: - Audio Playback
	private func playCurrentTrack() {
		let fileName = "\(padDevice.rawValue)_count_\(counter)"
		
		guard let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") else {
			print("❌ Audio file not found: \(fileName).mp3")
			return
		}
		
		do {
			try AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
			try AVAudioSession.sharedInstance().setActive(true)
			
			let volume = Float(self.padVolume) / 10

			audioPlayer = try AVAudioPlayer(contentsOf: url)
			audioPlayer?.prepareToPlay()
			audioPlayer?.volume = volume
			audioPlayer?.currentTime = 0
			audioPlayer?.play()
			
			// print("▶️ Playing \(fileName).mp3")
		} catch {
			print("❌ Failed to play audio: \(error)")
		}
	}

	var body: some View {
		PadButton(
			padSize: padSize,
			padText: "¡\(counterText[String(counter)] ?? String(counter))!",
			isPressed: isPressed,
			padDevice: padDevice
		)
		//.id(padDevice)
		.simultaneousGesture(
			DragGesture(minimumDistance: 0)
				.onChanged { _ in
					if !isPressed {
						playCurrentTrack()
						isPressed = true
						// Increase counter (loop back to 1 after 4)
						counter = counter == 4 ? 1 : counter + 1
					}
				}
				.onEnded { _ in
					isPressed = false
				}
		)
	}
}
