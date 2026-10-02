//
//  PadButton.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 22/08/26.
//

import SwiftUI

/// Resolves the (regular, light) pad colors for a device + color style.
func resolvePadStyleColors(
	device: DeviceModel,
	style: PadColorStyleEnum
) -> (regular: Color, light: Color) {
	switch (device, style) {
	// DV14
	case (.dv14, .original):
		return (AppColors.GREEN, AppColors.GREEN_LIGHT)
	case (.dv14, .neon):
		return (AppColors.GREEN_NEON, AppColors.GREEN_NEON_LIGHT)
	case (.dv14, .pastel):
		return (AppColors.GREEN_PASTEL, AppColors.GREEN_PASTEL_LIGHT)
	
	// DV5
	case (.dv5, .original):
		return (AppColors.ORANGE, AppColors.ORANGE_LIGHT)
	case (.dv5, .neon):
		return (AppColors.ORANGE_NEON, AppColors.ORANGE_NEON_LIGHT)
	case (.dv5, .pastel):
		return (AppColors.ORANGE_PASTEL, AppColors.ORANGE_PASTEL_LIGHT)

	// DV55
	case (.dv55, .original):
		return (AppColors.WHITE, AppColors.WHITE_LIGHT)
	case (.dv55, .neon):
		return (AppColors.WHITE_NEON, AppColors.WHITE_NEON_LIGHT)
	case (.dv55, .pastel):
		return (AppColors.WHITE_PASTEL, AppColors.WHITE_PASTEL_LIGHT)

	// DVJ
	case (.dvj, .original):
		return (AppColors.BLUE, AppColors.BLUE_LIGHT)
	case (.dvj, .neon):
		return (AppColors.BLUE_NEON, AppColors.BLUE_NEON_LIGHT)
	case (.dvj, .pastel):
		return (AppColors.BLUE_PASTEL, AppColors.BLUE_PASTEL_LIGHT)

	// DV21
	case (.dv21, .original):
		return (AppColors.YELLOW, AppColors.YELLOW_LIGHT)
	case (.dv21, .neon):
		return (AppColors.YELLOW_NEON, AppColors.YELLOW_NEON_LIGHT)
	case (.dv21, .pastel):
		return (AppColors.YELLOW_PASTEL, AppColors.YELLOW_PASTEL_LIGHT)
	
	// DVCZ
	case (.dvcz, .original):
		return (AppColors.RED, AppColors.RED_LIGHT)
	case (.dvcz, .neon):
		return (AppColors.RED_NEON, AppColors.RED_NEON_LIGHT)
	case (.dvcz, .pastel):
		return (AppColors.RED_PASTEL, AppColors.RED_PASTEL_LIGTH)

	// DVCL
	case (.dvcl, .original):
		return (AppColors.PURPLE, AppColors.PURPLE_LIGHT)
	case (.dvcl, .neon):
		return (AppColors.PURPLE_NEON, AppColors.PURPLE_NEON_LIGHT)
	case (.dvcl, .pastel):
		return (AppColors.PURPLE_PASTEL, AppColors.PURPLE_PASTEL_LIGHT)

	default:
		switch style {
		case .neon:
			return (AppColors.RED_NEON, AppColors.RED_NEON_LIGHT)
		case .pastel:
			return (AppColors.RED_PASTEL, AppColors.RED_PASTEL_LIGTH)
		case .original:
			return (AppColors.RED, AppColors.RED_LIGHT)
		}
	}
}

struct PadButton: View {	var padSize: CGFloat = 100
	var padText: String
	var showDeviceName: Bool = false
	
	@Binding var isPressed: Bool
	
	@State var padDevice: DeviceModel

	@State private var colorRegular: Color = AppColors.ORANGE
	@State private var colorLight: Color = AppColors.ORANGE_LIGHT
	@State private var colorText: Color = AppColors.DARK

	// Pad visual theme (Solid / Stroke / Stencil), persisted via CoreData-PadThemeEnt.
	@ObservedObject private var themeState = PadThemeState.shared

	// Pad color style (Original / Neon / Pastel), persisted via PadColorStyleEnt.
	@ObservedObject private var colorStyleState = PadColorStyleState.shared

	func setColors(
		device: DeviceModel,
		style: PadStyleModel = .main,
		colorStyle: PadColorStyleEnum = .original
	) {
		let resolved = resolvePadStyleColors(device: device, style: colorStyle)
		colorRegular = resolved.regular
		colorLight = resolved.light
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
		.padding(1)
		.background(
			AppColors.DARK_TEXT
		)
		.cornerRadius(8)
		.onAppear() {
			setColors(
				device: padDevice,
				colorStyle: colorStyleState.colorStyle
			)
		}
		.onChange(of: padDevice) { _ in
			setColors(
				device: padDevice,
				colorStyle: colorStyleState.colorStyle
			)
		}
		.onChange(of: colorStyleState.colorStyle) { _ in
			setColors(
				device: padDevice,
				colorStyle: colorStyleState.colorStyle
			)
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
