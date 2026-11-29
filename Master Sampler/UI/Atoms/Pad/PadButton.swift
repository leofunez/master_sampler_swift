//
//  PadButton.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 22/08/26.
//

import SwiftUI

struct PadButton: View {
	var padSize: CGFloat = 100
	var padText: String
	var padIndex: String
	var showDeviceName: Bool = false
	
	@Binding var isPressed: Bool
	
	@State var padDevice: DeviceModel

	@State private var colorRegular: Color = AppColors.ORANGE
	@State private var colorLight:   Color = AppColors.ORANGE_LIGHT
	@State private var colorBorder:  Color = AppColors.ORANGE_BORDER
	@State private var colorText:    Color = AppColors.DARK

	// Pad visual theme (Solid / Stroke / Stencil), persisted via CoreData-PadThemeEnt.
	@ObservedObject private var padThemeState = PadThemeState.shared

	// Pad color style (Original / Neon / Vivid / Dark), persisted via PadColorStyleEnt.
	@ObservedObject private var colorStyleState = PadColorStyleState.shared
	
	// Background Color (White / Red / Silver / Golden / Army / Dark), persisted via BackgroundColorEnt
	@ObservedObject private var backgroundState = BackgroundColorState.shared
	
	private var isStroke: Bool {
		return (padThemeState.theme == .stroke || padThemeState.theme == .stencil)
	}

	func setColors(
		device: DeviceModel,
		style: PadStyleModel = .main,
		colorStyle: PadColorStyleEnum = .original
	) {
		let resolved = resolvePadStyleColors(device: device, style: colorStyle)
		colorRegular = resolved.regular
		colorLight   = resolved.light
		colorBorder  = resolved.border
	}
	
	func getOuterBorder() -> Color {
		switch backgroundState.background {
		case .red:
			return isStroke ? AppColors.DARK : AppColors.RED
		case .golden:
			return isStroke ? AppColors.DARK : AppColors.BG_GOLDEN
		case .aqua:
			return isStroke ? AppColors.DARK : AppColors.BG_AQUA
		default:
			return AppColors.DARK_TEXT
		}
	}
	
	var body: some View {
		HStack {
			switch padThemeState.theme {
			case .stroke:
				PadFlatStroke(
					padSize:        padSize,
					padText:        padText,
					padIndex:       padIndex,
					padDevice:      padDevice,
					showDeviceName: showDeviceName,
					isPressed:      isPressed,
					colorText:      colorText,
					colorRegular:   colorRegular,
					colorLight:     colorLight,
					colorBorder:    colorBorder
				)
			case .stencil:
				PadFlatStencil(
					padSize:        padSize,
					padText:        padText,
					padIndex:       padIndex,
					padDevice:      padDevice,
					showDeviceName: showDeviceName,
					colorRegular:   colorRegular,
					colorLight:     colorLight,
					colorBorder:    colorBorder,
					isPressed:      isPressed,
				)
			default:
				PadFlat(
					padSize:        padSize,
					padText:        padText,
					padIndex:       padIndex,
					padDevice:      padDevice,
					showDeviceName: showDeviceName,
					isPressed:      isPressed
				)
			}
		}
		.frame(width: padSize - 4, height: padSize - 4)

		.onAppear() {
			setColors(
				device: padDevice
			)
		}
		.onChange(of: padDevice) { _ in
			setColors(
				device: padDevice
			)
		}
		.onChange(of: colorStyleState.colorStyle) { _ in
			setColors(
				device: padDevice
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
