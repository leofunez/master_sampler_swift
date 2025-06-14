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

	@State private var counter: Int = 1
	@State private var audioPlayer: AVAudioPlayer?
	@State private var isPressed: Bool = false
	
	let colorRegular = AppColors.GREEN
	let colorLight = AppColors.GREEN_LIGHT
	let colorDark = AppColors.GREEN_DARK
	let colorText = AppColors.DARK
	
	// MARK: - Audio Playback
	private func playCurrentTrack() {
		let fileName = "dd14_count_\(counter)"
		
		guard let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") else {
			print("❌ Audio file not found: \(fileName).mp3")
			return
		}
		
		do {
			try AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
			try AVAudioSession.sharedInstance().setActive(true)
			
			audioPlayer = try AVAudioPlayer(contentsOf: url)
			audioPlayer?.prepareToPlay()
			audioPlayer?.volume = 0.3
			audioPlayer?.currentTime = 0
			audioPlayer?.play()
			
			// print("▶️ Playing \(fileName).mp3")
		} catch {
			print("❌ Failed to play audio: \(error)")
		}
	}
	
	var body: some View {
		Button(action: {
		}, label: {
			// VStack
			VStack {
				ZStack {
					// Main BG Color
					VStack {}
						.frame(maxWidth: padSize, maxHeight: padSize)
						.background(
							RadialGradient(
								colors: [
									colorLight,
									colorRegular
								],
								center: .center,
								startRadius: 10,
								endRadius: 60
							)
						)
						.cornerRadius(6)
						.padding(2)
					// .Main BG Color
					
					// Pad Text
					VStack(alignment: .leading) {
						Spacer()
						
						CText(
							text: "Count [\(counter)]",
							size: UIDevice.current.userInterfaceIdiom == .pad ? 12 : 10,
							color: colorText,
							weight: .regular
						)
						.frame(maxWidth: padSize, alignment: .leading)
						.foregroundColor(.black)
						.padding(.horizontal, isPressed ? 14 : 15)
						.padding(.vertical, isPressed ? 14 : 15)
					}
					// .Pad Text
				}
			}
			.cornerRadius(8)
			.frame(maxWidth: padSize, maxHeight: padSize)
			// .VStack
		})
		.buttonStyle(.plain)
		.aspectRatio(1, contentMode: .fit) // To fill height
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
