//
//  CounterPad.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 24/04/25.
//

import AudioKit
import SwiftUI

struct CounterPad: View {
	var trackName: String = ""
	var padSize: CGFloat
	var padDevice: DeviceModel = .dv14
	var padVolume: Float = 1.0
	var showDeviceName: Bool = true

	@State private var counter: Int = 1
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
	private func fileName(for count: Int) -> String {
		"\(padDevice.rawValue)_count_\(count)"
	}

	private func playCurrentTrack() {
		let player = AudioKitPlayerPool.shared.player(
			for: fileName(for: counter),
			volume: padVolume
		)

		player.play()
	}

	private func prewarmAllCounts() {
		for count in 1...4 {
			AudioKitPlayerPool.shared.player(for: fileName(for: count), volume: padVolume)
		}
	}

	var body: some View {
		PadButton(
			padSize: padSize,
			// 『』
			// «»
			// ¡!
			// padText: "🎤 \(counterText[String(counter)] ?? String(counter))!",
			// padText: "«\(counterText[String(counter)] ?? String(counter))»",
			padText: "¡\(counterText[String(counter)] ?? String(counter))!",
			showDeviceName: showDeviceName,
			isPressed: $isPressed,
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
		.onAppear {
			prewarmAllCounts()
		}
	}
}
