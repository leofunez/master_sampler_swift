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

	// Resets `counter` back to 1 after 5 seconds with no press, so a
	// cycle left mid-way (e.g. stopped on "Two!") doesn't stay stuck
	// there indefinitely — see rescheduleInactivityReset() below.
	@State private var inactivityTimer: Timer?
	private let inactivityResetDelay: TimeInterval = 5.0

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

	// MARK: - Inactivity reset
	// Called after every press. `padText` and `playCurrentTrack()` both
	// read `counter` directly, so resetting it back to 1 here is enough
	// to put both the displayed text ("One!") and the next sound played
	// (count_1) back to the start of the cycle — nothing else to reset.
	private func rescheduleInactivityReset() {
		inactivityTimer?.invalidate()
		inactivityTimer = nil

		// Only mid-cycle needs a reset — at rest (counter == 1) there's
		// nothing to time out.
		guard counter > 1 else { return }

		let timer = Timer.scheduledTimer(withTimeInterval: inactivityResetDelay, repeats: false) { _ in
			counter = 1
			inactivityTimer = nil
		}
		RunLoop.current.add(timer, forMode: .common)
		inactivityTimer = timer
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

						rescheduleInactivityReset()
					}
				}
				.onEnded { _ in
					isPressed = false
				}
		)
		.onAppear {
			prewarmAllCounts()
		}
		.onDisappear {
			inactivityTimer?.invalidate()
			inactivityTimer = nil
		}
	}
}
