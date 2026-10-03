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
			RoundedRectangle(cornerRadius: 9)
				.strokeBorder(
					AppColors.DARKEST,
					lineWidth: 2
				)
		)
		.padding(1)
		.overlay(
			RoundedRectangle(cornerRadius: 10)
				.strokeBorder(
					AppColors.DARK_TEXT.opacity(
						(padThemeState.theme != .stroke && padThemeState.theme != .stencil)
						? 1 : 0
					),
					lineWidth: 1
				)
		)
		.frame(width: padSize - 4, height: padSize - 4)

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
