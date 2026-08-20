//
//  Pad.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 7/04/25.
//

import AudioKit
import SwiftUI

struct PadButton: View {
	var padSize: CGFloat = 100
	var padText: String
	var showDeviceName: Bool = false

	// 1. Change isPressed to a @Binding
	// This allows the PadButton to change the value in the parent view.
	@Binding var isPressed: Bool

	// State variable to hold our cancellable timer task
	// @State private var inactivityWorkItem: DispatchWorkItem?

	@State var padDevice: DeviceModel

	// Colors
	@State private var colorRegular: Color = AppColors.ORANGE
	@State private var colorLight: Color = AppColors.ORANGE_LIGHT
	@State private var colorText: Color = AppColors.DARK

	func setColors(
		device: DeviceModel,
		style: PadStyleModel = .main
	) {
		switch device {
		case .dv14:
			colorRegular = AppColors.GREEN
			colorLight = AppColors.GREEN_LIGHT
		case .dv5:
			colorRegular = AppColors.ORANGE
			colorLight = AppColors.ORANGE_LIGHT
		case .dv55:
			colorRegular = AppColors.WHITE
			colorLight = AppColors.WHITE_LIGHT
		case .dvj:
			colorRegular = AppColors.BLUE
			colorLight = AppColors.BLUE_LIGHT
		case .dv21:
			colorRegular = AppColors.YELLOW
			colorLight = AppColors.YELLOW_LIGHT
		case .dvcz:
			colorRegular = AppColors.RED
			colorLight = AppColors.RED_LIGHT
		case .dvcl:
			colorRegular = AppColors.PURPLE
			colorLight = AppColors.PURPLE_LIGHT
		default:
			colorRegular = AppColors.RED
			colorLight = AppColors.RED_LIGHT
		}
	}

	var body: some View {
		ZStack {
			// Border
			VStack {}
				.frame(maxWidth: padSize, maxHeight: padSize)
				.border(
					colorLight.opacity(0.9),
					width: 5
				)
			// .Border

			// Main BG Color
			VStack {}
				.frame(maxWidth: padSize, maxHeight: padSize)
				.background(
					//isPressed ? colorLight : colorRegular
					RadialGradient(
						gradient: Gradient(colors: [
							colorLight, isPressed ? colorLight : colorRegular
						]),
						center: .center,
						startRadius: 10,
						endRadius: 70
					)
				)
				.cornerRadius(6)
				.padding(2)
			// .Main BG Color

			// Pad Text
			VStack(alignment: .leading) {
				if showDeviceName {
					let deviceName = padDevice.rawValue == "reggae"
					? "classic_urban"
					: padDevice.rawValue

					CText(
						text: "_\(deviceName)",
						size: UIDevice.current.userInterfaceIdiom == .pad ? 11 : 9,
						color: colorText.opacity(0.2),
						weight: .bold
					)
					.frame(maxWidth: padSize, alignment: .leading)
					.foregroundColor(.black)
				}

				Spacer()

				CText(
					text: padText,
					size: UIDevice.current.userInterfaceIdiom == .pad ? 12 : 9,
					color: colorText.opacity(isPressed ? 0.6 : 1),
					weight: .bold
				)
				.frame(maxWidth: padSize, alignment: .leading)
				.foregroundColor(.black)
			}
			.padding(.horizontal, 15)
			.padding(.vertical, 15)
			// .Pad Text
		}
		.cornerRadius(8)
		.frame(maxWidth: padSize, maxHeight: padSize)
		.buttonStyle(.plain)
		.aspectRatio(1, contentMode: .fit)
		.onAppear() {
			setColors(device: padDevice)
		}
		.onChange(of: padDevice) { _ in
			setColors(device: padDevice)
		}
		// 2. Add the .onChange modifier to track the isPressed state
		.onChange(of: isPressed) { pressed in
			// Always cancel the previous work item
			// inactivityWorkItem?.cancel()

			// If the button is pressed, schedule a new work item to turn it off
			if pressed {
				let workItem = DispatchWorkItem {
					isPressed = false
				}

				// Store the new work item and schedule it to run after 5 seconds
				// inactivityWorkItem = workItem
				// DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: workItem)
				// isPressed = false
			}
		}
	}
}

struct Pad: View {
	var trackName: String
	var padText: String
	var padVolume: Float // Volume from .json file
	var padSize: CGFloat
	var isRepeating: Bool

	@Binding var padDevice: DeviceModel

	@State private var isPressed: Bool = false
	@State private var volume: Float = 5.0

	// The voice actually in use for the *current* press/repeat, if any.
	//
	// IMPORTANT: this pad never caches a long-lived reference to an
	// AudioKitPlayer across renders. AudioKitPlayerPool now reuses voice
	// instances (that's the iOS 26 fix — see AudioKitPool.swift), which
	// means a voice this pad fetched earlier can silently be repurposed
	// by the pool for a *different* trackName later (LRU reassignment),
	// while this pad is still holding onto that same object. Caching
	// `padPlayer` in @State and only refreshing it on `padDevice` changes
	// (the previous approach) is exactly what caused sounds from one
	// device to play on another: the cached reference stayed valid as an
	// object, but its *content* had been swapped out from under it.
	//
	// The fix is to never hold a voice reference longer than the gesture
	// that's using it. `AudioKitPlayerPool.player(for:volume:)` is a
	// cheap dictionary lookup in the common case, so resolving fresh on
	// every press has no real cost — and it guarantees this pad always
	// plays whatever the pool currently has loaded for `trackName`,
	// which is the only thing that can ever be correct.
	@State private var activePlayer: AudioKitPlayer?

	init(
		trackName: String,
		padText: String,
		padDevice: Binding<DeviceModel>,
		padVolume: Float,
		padSize: CGFloat = 100,
		isRepeating: Bool = false
	) {
		self.trackName = trackName
		self.padText = padText
		self._padDevice = padDevice
		self.padVolume = padVolume
		self.padSize = padSize
		self.isRepeating = isRepeating

		let computedVolume = Float(padVolume)
		self._volume = State(initialValue: computedVolume)
	}

	var body: some View {
		PadButton(
			padSize: padSize,
			padText: padText,
			isPressed: $isPressed,
			padDevice: padDevice
		)
		.id("\(padDevice)-\(trackName)")
		.frame(width: padSize, height: padSize)
		/*
		.simultaneousGesture(
			DragGesture(minimumDistance: 0)
				.onChanged { _ in
					if !isPressed {
						if isRepeating {
							padPlayer.startNoteRepeat()
						} else {
							padPlayer.play()
						}

						isPressed = true
					}
				}
				.onEnded { _ in
					isPressed = false
					padPlayer.stopNoteRepeat()
				}
		)
		.onLongPressGesture(minimumDuration: 0) {
			/*
			if isRepeating {
				padPlayer.startNoteRepeat()
			}
			*/
		} onPressingChanged: { isPressing in
			if !isPressing {
				padPlayer.stopNoteRepeat()
			}
		}
		*/
		.gesture(
			DragGesture(minimumDistance: 0)
				.onChanged { _ in
					if !isPressed {
						//print("👇 Finger down!")

						let player = AudioKitPlayerPool.shared.player(
							for: trackName,
							volume: Float(padVolume)
						)
						player.volume = Float(padVolume)
						activePlayer = player

						if isRepeating {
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
			AudioKitPlayerPool.shared.player(
				for: trackName,
				volume: Float(padVolume)
			).volume = Float(padVolume)
		}
		// .HStack
	}
}

struct PadMaker: View {
	var trackName: String
	var padText: String
	var padDevice: DeviceModel = .dv14
	var padVolume: Float // Volume from .json file
	var padSize: CGFloat
	var isRepeating: Bool

	// See the matching comment in Pad — never cache a voice reference
	// across renders, only for the duration of an active press.
	@State private var activePlayer: AudioKitPlayer?

	@State private var isPressed: Bool = false
	@State private var volume: Float = 1.0

	init(
		trackName: String,
		padText: String,
		padDevice: DeviceModel,
		padVolume: Float,
		padSize: CGFloat = 100,
		isRepeating: Bool = false
	) {
		self.trackName = trackName
		self.padText = padText
		self.padDevice = padDevice
		self.padVolume = padVolume
		self.padSize = padSize
		self.isRepeating = isRepeating

		// Init Player
		//volume = Float(padVolume)
		let computedVolume = Float(padVolume)
		self._volume = State(initialValue: computedVolume)
	}

	func resetPad() {
		volume = padVolume
	}

	var body: some View {
		PadButton(
			padSize: padSize,
			padText: padText,
			showDeviceName: true,
			isPressed: $isPressed,
			padDevice: padDevice
		)
		.id("\(padDevice)-\(trackName)")
		/*
		.simultaneousGesture(
			DragGesture(minimumDistance: 0)
				.onChanged { _ in
					if !isPressed {
						if isRepeating {
							padPlayer.startNoteRepeat()
						} else {
							padPlayer.play()
						}
						//padPlayer.play()
						isPressed = true
					}
				}
				.onEnded { _ in
					isPressed = false
					padPlayer.stopNoteRepeat()
				}
		)
		.onLongPressGesture(minimumDuration: 0) {
			if isRepeating {
				padPlayer.startNoteRepeat()
			}
		} onPressingChanged: { isPressing in
			if !isPressing {
				padPlayer.stopNoteRepeat()
			}
		}
		*/
		.gesture(
			DragGesture(minimumDistance: 0)
				.onChanged { _ in
					if !isPressed {
						//print("👇 Finger down!")

						let player = AudioKitPlayerPool.shared.player(
							for: trackName,
							volume: Float(padVolume)
						)
						player.volume = Float(padVolume)
						activePlayer = player

						if isRepeating {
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
		.onChange(of: padDevice) { _ in
			resetPad()
		}
		.onAppear() {
			volume = Float(padVolume)
			AudioKitPlayerPool.shared.player(
				for: trackName,
				volume: Float(padVolume)
			).volume = Float(padVolume)
		}
	}
}
