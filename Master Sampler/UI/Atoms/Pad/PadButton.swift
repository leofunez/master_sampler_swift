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
			if (colorStyleState.colorStyle == .dark) {
				PadDark(
					padSize:        padSize,
					padText:        padText,
					padIndex:       padIndex,
					padDevice:      padDevice,
					showDeviceName: showDeviceName,
					isPressed:      isPressed
				)
			} else {
				switch padThemeState.theme {
				case .solid:
					PadSolid(
						padSize:        padSize,
						padText:        padText,
						padIndex:       padIndex,
						padDevice:      padDevice,
						showDeviceName: showDeviceName,
						colorText:      colorText,
						colorRegular:   colorRegular,
						colorLight:     colorLight,
						colorBorder:    colorBorder,
						isPressed:      isPressed
					)
				case .stencil:
					PadStroke(
						padSize:        padSize,
						padText:        padText,
						padIndex:       padIndex,
						padDevice:      padDevice,
						padColor:       isPressed ? colorLight : colorRegular,
						showDeviceName: showDeviceName,
						colorRegular:   colorRegular,
						colorLight:     colorLight,
						colorBorder:    colorBorder,
						isPressed:      isPressed,
						isStroke:       false
					)
				case .stroke:
					PadStroke(
						padSize:        padSize,
						padText:        padText,
						padIndex:       padIndex,
						padDevice:      padDevice,
						padColor:       isPressed ? colorLight : colorRegular,
						showDeviceName: showDeviceName,
						colorRegular:   colorRegular,
						colorLight:     colorLight,
						colorBorder:    colorBorder,
						isPressed:      isPressed,
						isStroke:       true
					)
				}
			}
		}
		.padding(2)
		.overlay(
			// White corners bright
			RoundedRectangle(cornerRadius: 10)
				.strokeBorder(
					AppColors.WHITE,
					lineWidth: 2
				)
		)
		.overlay(
			// Inner border
			RoundedRectangle(cornerRadius: 9)
				.strokeBorder(
					AppColors.DARKEST,
					lineWidth: 2
				)
		)
		.padding(1)
		.overlay(
			// Outer border
			RoundedRectangle(cornerRadius: 10)
				.strokeBorder(
					(
						backgroundState.background == .dark ||
						backgroundState.background == .gray
					) ? getOuterBorder() : AppColors.DARKEST,
 					//getOuterBorder(),
					//AppColors.DARKEST,
					lineWidth: 1
				)
		)
		.frame(width: padSize - 4, height: padSize - 4)
		.shadow(
			color: .black.opacity(
				isPressed ? 0 : (
					backgroundState.background == .dark ||
					backgroundState.background == .gray
				) ? 0 : 0.6
			),
			radius: 4, x: isPressed ? 0 : 4, y: isPressed ? 0 : 4
		)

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
