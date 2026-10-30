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
	var padVolume: Float // Volume from .json file
	var padSize: CGFloat

	@Binding var padDevice: DeviceModel

	@State private var isPressed: Bool = false
	@State private var volume: Float = 5.0

	@State private var activePlayer: AudioKitPlayer?

	init(
		trackName: String,
		padText: String,
		padIndex: String,
		padDevice: Binding<DeviceModel>,
		padVolume: Float,
		padSize: CGFloat = 100
	) {
		self.trackName = trackName
		self.padText = padText
		self.padIndex = padIndex
		self._padDevice = padDevice
		self.padVolume = padVolume
		self.padSize = padSize

		let computedVolume = Float(padVolume)
		self._volume = State(initialValue: computedVolume)
	}

	var body: some View {
		PadButton(
			padSize: padSize,
			padText: padText,
			padIndex: padIndex,
			isPressed: $isPressed,
			padDevice: padDevice
		)
		.id("\(padDevice)-\(trackName)")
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
			}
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
