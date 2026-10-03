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
		.gesture(
			DragGesture(minimumDistance: 0)
				.onChanged { _ in
					if !isPressed {
						//print("👇 Finger down!")

						let player = AudioKitPlayerPool.shared.player(
							for: trackName,
							volume: Float(padVolume)
						)
						activePlayer = player

						// Global repeat state - see RepeatState.swift
						if RepeatState.shared.isRepeating {
							player.startNoteRepeat()
						} else {
							player.play()
						}

						isPressed = true
					}
				}
				.onEnded { _ in
					//print("👆 Finger up!")

					isPressed = false
					activePlayer?.stopNoteRepeat()
					activePlayer = nil
				}
		)
		.onLongPressGesture(
			minimumDuration: 0,
			perform: {
				print("🆓 \(padText) was unlocked!")
				isPressed = false
				activePlayer?.stopNoteRepeat()
				activePlayer = nil
			}
		)
		.onAppear() {
			_ = AudioKitPlayerPool.shared.player(
				for: trackName,
				volume: Float(padVolume)
			)
		}
		.onDisappear() {
			activePlayer?.stopNoteRepeat()
			activePlayer = nil
		}
		// .HStack
	}
}
