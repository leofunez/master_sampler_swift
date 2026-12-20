//
//  PadCounter.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 22/08/26.
//

import AudioKit
import SwiftUI

struct PadCounter: View {
	var trackName: String = ""
	var padIndex: String
	var padSize: CGFloat
	var padDevice: DeviceModel = .dv14
	var showDeviceName: Bool = true
	
	@Binding var padVolume: Float
	
	@State private var counter: Int = 1
	@State private var isPressed: Bool = false

	// MIDI presses land here via MIDIPadPressState (set by MIDIMapper on
	// Note On, cleared on Note Off) so a bound note advances the counter
	// exactly like a finger tap.
	@ObservedObject private var midiPressState = MIDIPadPressState.shared
	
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

	/// One counter step: play the current count sound, advance 1...4 (wrapping
	/// to 1), and restart the inactivity reset. Shared by touch and MIDI.
	private func pressCounter() {
		guard !isPressed else {
			return
		}
		
		playCurrentTrack()

		isPressed = true
		counter = counter == 4 ? 1 : counter + 1

		rescheduleInactivityReset()
	}
	
	private func prewarmAllCounts() {
		let tracks = (1...4).map { count in
			(name: fileName(for: count), volume: padVolume)
		}
		AudioKitPlayerPool.shared.prewarm(tracks: tracks)
	}
	
	// MARK: - Counter reset
	// Puts the cycle back to the start: `padText` and `playCurrentTrack()`
	// both read `counter` directly, so this alone is enough to reset both
	// the displayed text ("One!") and the next sound played (count_1) —
	// and it cancels any pending inactivity timer, since there's nothing
	// left to time out once we're already at rest.
	private func resetCounter() {
		inactivityTimer?.invalidate()
		inactivityTimer = nil
		counter = 1
	}
	
	// MARK: - Inactivity reset
	// Called after every press. Restarts the 5s countdown so each new tap
	// pushes the reset further out, or clears it entirely once back at
	// counter == 1 (nothing to time out at rest).
	private func rescheduleInactivityReset() {
		inactivityTimer?.invalidate()
		inactivityTimer = nil
		
		guard counter > 1 else { return }
		
		let timer = Timer.scheduledTimer(withTimeInterval: inactivityResetDelay, repeats: false) { _ in
			resetCounter()
		}
		RunLoop.current.add(timer, forMode: .common)
		inactivityTimer = timer
	}
	
	var body: some View {
		PadButton(
			padSize: padSize,
			padText: "¡\(counterText[String(counter)] ?? String(counter))!",
			padIndex: padIndex,
			showDeviceName: showDeviceName,
			isPressed: $isPressed,
			padDevice: padDevice
		)
		.instantTouch(
			onBegan: {
				pressCounter()
			},
			onEnded: {
				isPressed = false
			}
		)
		.onChange(of: midiPressState.pressedPadIndex) { newValue in
			if newValue == padIndex {
				pressCounter()
			} else {
				isPressed = false
			}
		}
		.onAppear {
			prewarmAllCounts()
		}
		.onDisappear {
			inactivityTimer?.invalidate()
			inactivityTimer = nil
			resetCounter()
		}
	}
}
