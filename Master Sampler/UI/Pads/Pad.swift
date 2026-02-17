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

	private var padPlayer: AudioKitPlayer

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
		self.padPlayer = AudioKitPlayerPool.shared.player(
			for: trackName,
			volume: computedVolume
		)
	}

	var body: some View {
		PadButton(
			padSize: padSize,
			padText: padText,
			isPressed: $isPressed,
			padDevice: padDevice
		)
		.id(padDevice)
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
						print("👇 Finger down!")

						if isRepeating {
							padPlayer.startNoteRepeat()
						} else {
							padPlayer.play()
						}

						isPressed = true
					}
				}
				.onEnded { _ in
					print("👆 Finger up!")

					isPressed = false
					padPlayer.stopNoteRepeat()
				}
		)
		.onLongPressGesture(
			minimumDuration: 0,
			perform: {
				print("🆓 \(padText) was unlocked!")
				isPressed = false
				padPlayer.stopNoteRepeat()
			}
		)
		.onChange(of: padDevice) { _ in
			padPlayer.volume = Float(padVolume)
			padPlayer.trackName = trackName
		}
		.onAppear() {
			padPlayer.volume = Float(padVolume)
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
	
	private var padPlayer: AudioKitPlayer
	
	@State private var isPressed: Bool = false
	@State private var volumeChanged: Bool = false
	@State private var volume: Float = 1.0
	
	@State private var lastPoint: CGPoint? = nil
	@State private var accumulatedDistance: CGFloat = 0.0
	@State private var padFrames: [CGRect] = Array(repeating: .zero, count: 15)
	@State private var currentPadIndex: Int? = nil
	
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
		self.padPlayer = AudioKitPlayerPool.shared.player(
			for: trackName,
			volume: computedVolume
		)
	}
	
	func resetPad() {
		volume = padVolume

		padPlayer.volume = padVolume
		padPlayer.trackName = trackName
	}
	
	var body: some View {
		PadButton(
			padSize: padSize,
			padText: padText,
			showDeviceName: true,
			isPressed: $isPressed,
			padDevice: padDevice
		)
		.id(padDevice)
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
						print("👇 Finger down!")

						if isRepeating {
							padPlayer.startNoteRepeat()
						} else {
							padPlayer.play()
						}

						isPressed = true
					}
				}
				.onEnded { _ in
					print("👆 Finger up!")

					isPressed = false
					padPlayer.stopNoteRepeat()
				}
		)
		.onLongPressGesture(
			minimumDuration: 0,
			perform: {
				print("🆓 \(padText) was unlocked!")
				isPressed = false
				padPlayer.stopNoteRepeat()
			}
		)
		.onChange(of: padDevice) { _ in
			resetPad()
		}
		.onAppear() {
			volume = Float(padVolume)
			padPlayer.volume = Float(padVolume)
		}
	}
}
