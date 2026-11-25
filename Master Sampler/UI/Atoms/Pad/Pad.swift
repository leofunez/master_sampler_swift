//
//  Pad.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 7/04/25.
//

import AudioKit
import SwiftUI

struct Pad: View {
	var trackName: String
	var padText: String
	var padIndex: String
	var padSize: CGFloat

	@Binding var padDevice: DeviceModel
	@Binding var padVolume: Float

	@State private var isPressed: Bool = false
	@State private var volume: Float = 5.0

	@State private var activePlayer: AudioKitPlayer?

	// GLISS
	// Optional touch hooks forwarded to instantTouch. Used by MakerView's
	// gliss: onTouchBegan records which pad the touch started on, onMoved
	// reports every movement with the location inside this pad.
	var onTouchBegan: (() -> Void)? = nil
	var onMoved: ((CGPoint) -> Void)? = nil

	init(
		trackName: String,
		padText: String,
		padIndex: String,
		padDevice: Binding<DeviceModel>,
		padVolume: Binding<Float>,
		padSize: CGFloat = 100,
		// Gliss
		onTouchBegan: (() -> Void)? = nil,
		onMoved: ((CGPoint) -> Void)? = nil
	) {
		self.trackName = trackName
		self.padText = padText
		self.padIndex = padIndex
		self._padDevice = padDevice
		self._padVolume = padVolume
		self.padSize = padSize
		// Gliss
		self.onTouchBegan = onTouchBegan
		self.onMoved = onMoved
	}

	var body: some View {
		PadButton(
			padSize: padSize,
			padText: padText,
			padIndex: padIndex,
			isPressed: $isPressed,
			padDevice: padDevice
		)
		.id("\(padDevice)-\(trackName)-\(padVolume)")
		.frame(width: padSize, height: padSize)
		// instantTouch fires at touchesBegan — same timing as a Timer callback,
		// before SwiftUI's gesture disambiguation pipeline runs.
		// This is why repeat feels instant: it uses a Timer. Now single taps do too.
		.instantTouch(
			onBegan: {
				guard !isPressed else { return }
				let player = AudioKitPlayerPool.shared.player(
					for: trackName,
					volume: Float(padVolume)
				)
				activePlayer = player
				if RepeatState.shared.isRepeating {
					player.startNoteRepeat()
				} else {
					player.play()
				}
				isPressed = true
			},
			onEnded: {
				isPressed = false
				activePlayer?.stopNoteRepeat()
				activePlayer = nil
			},
			// Gliss
			onTouchBegan: onTouchBegan,
			onMoved: onMoved
		)
		.onAppear() {
			AudioKitPlayerPool.shared.prewarm(tracks: [
				(name: trackName, volume: Float(padVolume))
			])
		}
		.onDisappear() {
			activePlayer?.stopNoteRepeat()
			activePlayer = nil
		}
	}
}
