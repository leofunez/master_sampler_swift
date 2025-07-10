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
	var isPressed: Bool = false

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
		case .dd14:
			colorRegular = AppColors.GREEN
			colorLight = AppColors.GREEN_LIGHT
		case .sk5:
			colorRegular = AppColors.ORANGE
			colorLight = AppColors.ORANGE_LIGHT
		case .djx:
			colorRegular = AppColors.BLUE
			colorLight = AppColors.BLUE_LIGHT
		case .dd55:
			colorRegular = AppColors.WHITE
			colorLight = AppColors.WHITE_LIGHT
		case .dd9:
			colorRegular = AppColors.INDIGO
			colorLight = AppColors.INDIGO_LIGHT
		case .sa21:
			colorRegular = AppColors.GREEN2
			colorLight = AppColors.GREEN2_LIGHT
		case .mt500:
			colorRegular = AppColors.YELLOW
			colorLight = AppColors.YELLOW_LIGHT
		case .cz230s:
			colorRegular = AppColors.PURPLE
			colorLight = AppColors.PURPLE_LIGHT
		case .reggae:
			colorRegular = AppColors.GREEN3
			colorLight = AppColors.GREEN3_LIGHT
		default:
			colorRegular = AppColors.RED
			colorLight = AppColors.RED_LIGHT
		}
	}

	var body: some View {
		ZStack {
			// Main BG Color
			VStack {}
				.frame(maxWidth: padSize, maxHeight: padSize)
				.background(
					isPressed ? colorLight : colorRegular
				)
				.cornerRadius(6)
				.padding(2)
			// .Main BG Color

			// Pad Text
			VStack(alignment: .leading) {
				if showDeviceName {
					CText(
						text: "_\(padDevice.rawValue)",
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
					color: colorText,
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
	}
}

struct Pad: View {
	var trackName: String
	var padText: String
	var padVolume: Int // Volume from .json file
	var padSize: CGFloat
	var isRepeating: Bool

	@Binding var padDevice: DeviceModel

	@State private var isPressed: Bool = false
	@State private var volume: Float = 0.5

	private var padPlayer: AudioKitPlayer

	init(
		trackName: String,
		padText: String,
		padDevice: Binding<DeviceModel>,
		padVolume: Int,
		padSize: CGFloat = 100,
		isRepeating: Bool = false
	) {
		self.trackName = trackName
		self.padText = padText
		self._padDevice = padDevice
		self.padVolume = padVolume
		self.padSize = padSize
		self.isRepeating = isRepeating

		let computedVolume = Float(padVolume) / 10
		self._volume = State(initialValue: computedVolume)
		/*
		self.padPlayer = AudioKitPlayer(
			trackName: trackName,
			volume: computedVolume
		)
		*/
		self.padPlayer = AudioKitPlayerPool.shared.player(
			for: trackName,
			volume: Float(padVolume) / 10
		)
	}

	var body: some View {
		PadButton(
			padSize: padSize,
			padText: padText,
			isPressed: isPressed,
			padDevice: padDevice
		)
		.id(padDevice)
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
			if isRepeating {
				padPlayer.startNoteRepeat()
			}
		} onPressingChanged: { isPressing in
			if !isPressing {
				padPlayer.stopNoteRepeat()
			}
		}
		.onChange(of: padDevice) { _ in
			volume = Float(padVolume) / 10
			
			padPlayer.volume = Float(padVolume) / 10
			padPlayer.trackName = trackName
		}
		.onAppear() {
			padPlayer.volume = Float(padVolume) / 10
		}
		// .HStack
	}
}

struct PadMaker: View {
	var trackName: String
	var padText: String
	var padDevice: DeviceModel = .dd14
	var padVolume: Int // Volume from .json file
	var padSize: CGFloat
	var isRepeating: Bool
	
	private var padPlayer: Player
	
	@State private var isPressed: Bool = false
	@State private var volumeChanged: Bool = false
	@State private var volume: Float = 0.5
	
	@State private var lastPoint: CGPoint? = nil
	@State private var accumulatedDistance: CGFloat = 0.0
	@State private var padFrames: [CGRect] = Array(repeating: .zero, count: 15)
	@State private var currentPadIndex: Int? = nil
	
	init(
		trackName: String,
		padText: String,
		padDevice: DeviceModel,
		padVolume: Int,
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
		volume = Float(padVolume) / 10
		self.padPlayer = Player(
			trackName: trackName,
			volume: Float(self.padVolume) / 10 // From 0.0 to 1.0
		)
	}
	
	func resetPad() {
		volume = Float(padVolume) / 10

		padPlayer.volume = AUValue(volume) * 2.0
		padPlayer.trackName = trackName
	}
	
	var body: some View {
		PadButton(
			padSize: padSize,
			padText: padText,
			showDeviceName: true,
			isPressed: isPressed,
			padDevice: padDevice
		)
		.id(padDevice)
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
		.onChange(of: padDevice) { _ in
			resetPad()
		}
		.onAppear() {
			volume = Float(padVolume) / 10
			padPlayer.volume = AUValue(volume) * 2.0
		}
	}
}
