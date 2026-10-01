//
//  PadButton.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 22/08/26.
//

import AudioKit
import SwiftUI

struct PadSolid: View {
	var padSize: CGFloat = 100
	var padText: String
	var padDevice: DeviceModel
	var showDeviceName: Bool = false
	var colorText: Color
	var colorRegular: Color
	var colorLight: Color
	var isPressed: Bool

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
			.padding(15)
			// .Pad Text
		}
		.cornerRadius(8)
		.frame(maxWidth: padSize, maxHeight: padSize)
		.buttonStyle(.plain)
		.aspectRatio(1, contentMode: .fit)
	}
}

struct PadStroke: View {
	var padSize: CGFloat = 100
	var padText: String
	var padDevice: DeviceModel
	var padColor: Color = AppColors.GREEN
	var showDeviceName: Bool = false
	var colorRegular: Color
	var colorLight: Color
	var isPressed: Bool
	var isStroke: Bool = false
	
	private let darkColor: Color = AppColors.DARK
	private let darkerColor: Color = AppColors.DARKER
	private let padRadius: CGFloat = 8
	private let innerBgSize: CGFloat = 90

	var body: some View {
		ZStack {
			// 1. Device Border
			RoundedRectangle(cornerRadius: padRadius - 2)
				.fill(padColor)
			
			// 2. Cross
			if(!isStroke) {
				Group {
					// Vertical line
					Rectangle()
						.fill(darkerColor)
						.frame(width: 8, height: padSize)
					
					// Horizontal line
					Rectangle()
						.fill(darkerColor)
						.frame(width: padSize, height: 10)
				}
			}
			
			// 3. Center BG
			RoundedRectangle(cornerRadius: padRadius - (isPressed ? 3 : 4))
				.fill(
					RadialGradient(
						colors: [darkColor, darkerColor],
						center: .center,
						startRadius: 0,
						endRadius: isPressed ? 60 : 40
					)
				)
				.frame(
					width: padSize - (isPressed ? 12 : 10),
					height: padSize - (isPressed ? 12 : 10)
				)
			
			// 4. Text
			VStack {
				Spacer()
				
				HStack {
					CText(
						text: padText,
						size: 8,
						color: isPressed ? AppColors.WHITE.opacity(0.9) : AppColors.GRAY_LIGHT,
						weight: .bold
					)
					
					Spacer()
				}
			}
			.padding(14) // Adjust the text inside the pad
		}
		.frame(width: padSize, height: padSize)
		.background(darkerColor)
	}
}

struct PadButton: View {
	var padSize: CGFloat = 100
	var padText: String
	var showDeviceName: Bool = false
	
	@Binding var isPressed: Bool
	
	@State var padDevice: DeviceModel

	@State private var colorRegular: Color = AppColors.ORANGE
	@State private var colorLight: Color = AppColors.ORANGE_LIGHT
	@State private var colorText: Color = AppColors.DARK

	// Pad visual theme (Solid / Stroke / Stencil), persisted via CoreData-PadThemeEnt.
	@ObservedObject private var themeState = PadThemeState.shared
	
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
		HStack {
			switch themeState.theme {
			case .solid:
				PadSolid(
					padSize:        padSize,
					padText:        padText,
					padDevice:      padDevice,
					showDeviceName: showDeviceName,
					colorText:      colorText,
					colorRegular:   colorRegular,
					colorLight:     colorLight,
					isPressed:      isPressed
				)
			case .stencil:
				PadStroke(
					padSize:        padSize,
					padText:        padText,
					padDevice:      padDevice,
					padColor:       isPressed ? colorLight : colorRegular,
					showDeviceName: showDeviceName,
					colorRegular:   colorRegular,
					colorLight:     colorLight,
					isPressed:      isPressed,
					isStroke:       false
				)
			case .stroke:
				PadStroke(
					padSize:        padSize,
					padText:        padText,
					padDevice:      padDevice,
					padColor:       isPressed ? colorLight : colorRegular,
					showDeviceName: showDeviceName,
					colorRegular:   colorRegular,
					colorLight:     colorLight,
					isPressed:      isPressed,
					isStroke:       true
				)
			}

		}
		.onAppear() {
			setColors(device: padDevice)
		}
		.onChange(of: padDevice) { _ in
			setColors(device: padDevice)
		}
		.onChange(of: isPressed) { pressed in
			if pressed {
				let workItem = DispatchWorkItem {
					isPressed = false
				}
			}
		}
	}
}
