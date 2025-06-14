//
//  Pad.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 7/04/25.
//

import SwiftUI

struct PadButton: View {
	var padSize: CGFloat = 100
	var padText: String
	var showDeviceName: Bool = false
	
	@State var padDevice: DeviceModel
	@State private var isPressed: Bool = false

	// Colors
	@State private var colorRegular: Color = AppColors.ORANGE
	@State private var colorLight: Color = AppColors.ORANGE_LIGHT
	@State private var colorDark: Color = AppColors.ORANGE_DARK
	@State private var colorText: Color = AppColors.DARK
	
	func setColors(
		device: DeviceModel,
		style: PadStyleModel = .main
	) {
		switch device {
		case .dd14:
			colorRegular = AppColors.GREEN
			colorLight = AppColors.GREEN_LIGHT
			colorDark = AppColors.GREEN_DARK
			colorText = AppColors.DARK
		case .sk5:
			colorRegular = AppColors.ORANGE
			colorLight = AppColors.ORANGE_LIGHT
			colorDark = AppColors.ORANGE_DARK
			colorText = AppColors.DARK
		case .djx:
			colorRegular = AppColors.BLUE
			colorLight = AppColors.BLUE_LIGHT
			colorDark = AppColors.BLUE_DARK
			colorText = AppColors.DARK
		case .dd55:
			colorRegular = AppColors.WHITE
			colorLight = AppColors.WHITE_LIGHT
			colorDark = AppColors.WHITE_DARK
			colorText = AppColors.DARK
		case .dd9:
			colorRegular = AppColors.INDIGO
			colorLight = AppColors.INDIGO_LIGHT
			colorDark = AppColors.INDIGO_DARK
			colorText = AppColors.DARK
		case .sa21:
			colorRegular = AppColors.GREEN2
			colorLight = AppColors.GREEN2_LIGHT
			colorDark = AppColors.GREEN2_DARK
			colorText = AppColors.DARK
		case .mt500:
			colorRegular = AppColors.ORANGE2
			colorLight = AppColors.ORANGE2_LIGHT
			colorDark = AppColors.ORANGE2_DARK
			colorText = AppColors.DARK
		default:
			colorRegular = AppColors.RED
			colorLight = AppColors.RED_LIGHT
			colorDark = AppColors.RED_DARK
			colorText = AppColors.DARK
		}
	}
	
	var body: some View {
		Button(action: {}, label: {
			// VStack
			VStack {
				ZStack {
					// Main BG Color
					VStack {}
						.frame(maxWidth: padSize, maxHeight: padSize)
						.background(
							/*
							RadialGradient(
								colors: [
									colorLight,
									colorRegular
								],
								center: .center,
								startRadius: 10,
								endRadius: 60
							)
							*/
							colorRegular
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
			}
			.cornerRadius(8)
			.frame(maxWidth: padSize, maxHeight: padSize)
			// .VStack
		})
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
	var padSize: CGFloat = 100
	
	private var padPlayer: Player
	
	@Binding var padDevice: DeviceModel
	
	@State private var isPressed: Bool = false
	@State private var volume: Float = 0.5
	
	init(
		trackName: String,
		padText: String,
		padDevice: Binding<DeviceModel>,
		padVolume: Int,
		padSize: CGFloat
	) {
		self.trackName = trackName
		self.padText = padText
		self._padDevice = padDevice
		self.padVolume = padVolume
		self.padSize = padSize
		
		// Init Player
		volume = Float(padVolume) / 10
		self.padPlayer = Player(
			trackName: trackName,
			volume: Float(self.padVolume) / 10 // From 0.0 to 1.0
		)
	}
	
	var body: some View {
		Group {
			ZStack {
				PadButton(
					padSize: padSize,
					padText: padText,
					padDevice: padDevice
				)
				.id(padDevice)
				.simultaneousGesture(
					DragGesture(minimumDistance: 0)
						.onChanged { _ in
							if !isPressed {
								padPlayer.play()
								isPressed = true
							}
						}
						.onEnded { _ in
							isPressed = false
						}
				)
			}
		}
		// .HStack
		.onChange(of: padDevice) { _ in
			volume = Float(padVolume) / 10
			
			padPlayer.volume = Float(padVolume) / 10
			padPlayer.trackName = trackName
		}
		.onAppear() {
			padPlayer.volume = Float(padVolume) / 10
		}
	}
}

struct PadMaker: View {
	var trackName: String
	var padText: String
	var padDevice: DeviceModel = .dd14
	var padVolume: Int // Volume from .json file
	var padSize: CGFloat = 100
	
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
		padSize: CGFloat
	) {
		self.trackName = trackName
		self.padText = padText
		self.padDevice = padDevice
		self.padVolume = padVolume
		self.padSize = padSize
		
		// Init Player
		volume = Float(padVolume) / 10
		self.padPlayer = Player(
			trackName: trackName,
			volume: Float(self.padVolume) / 10 // From 0.0 to 1.0
		)
	}
	
	func resetPad() {
		volume = Float(padVolume) / 10
		
		padPlayer.volume = Float(padVolume) / 10
		padPlayer.trackName = trackName
	}
	
	var body: some View {
		Group {
			ZStack {
				// Button
				PadButton(
					padSize: padSize,
					padText: padText,
					showDeviceName: true,
					padDevice: padDevice
				)
				.id(padDevice)
				.simultaneousGesture(
					DragGesture(minimumDistance: 0)
						.onChanged { _ in
							if !isPressed {
								padPlayer.play()
								isPressed = true
							}
						}
						.onEnded { _ in
							isPressed = false
						}
				)
				/*
				.gesture(
					DragGesture(minimumDistance: 0)
						.onChanged { value in
							let location = value.location
							
							// Check if finger is inside any pad
							for (index, frame) in padFrames.enumerated() {
								if frame.contains(location), currentPadIndex != index {
									currentPadIndex = index
									padPlayer.play()
									isPressed = true
									break
								}
							}
						}
						.onEnded { _ in
							currentPadIndex = nil
							isPressed = true
						}
				)
				*/
				/*
				.simultaneousGesture(
					DragGesture(minimumDistance: 0)
						.onChanged { value in
							let current = value.location
							
							if let last = lastPoint {
								let dx = current.x - last.x
								let dy = current.y - last.y
								let distance = sqrt(dx * dx + dy * dy)
								
								accumulatedDistance += distance
								
								// Trigger sound every 10 points (~1cm on screen)
								if accumulatedDistance >= 30 {
									if !isPressed {
										padPlayer.play()
										isPressed = true
									} else {
										isPressed = false
									}
									accumulatedDistance = 0
								}
							}
							
							lastPoint = current
						}
						.onEnded { _ in
							isPressed = false
							lastPoint = nil
							accumulatedDistance = 0
						}
				)
				*/
				// .Button
			}
		}
		// .HStack
		.onChange(of: padDevice) { _ in
			resetPad()
		}
		.onAppear() {
			padPlayer.volume = Float(padVolume) / 10
		}
	}
}
