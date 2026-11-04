//
//  PadDark.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 2/10/26.
//

import SwiftUI

struct PadDark: View {
	var padSize: CGFloat = 100
	var padText: String
	var padIndex: String
	var padDevice: DeviceModel
	var showDeviceName: Bool = false
	var isPressed: Bool
	
	// Pad visual theme (Solid / Stroke / Stencil), persisted via CoreData-PadThemeEnt.
	@ObservedObject private var padThemeState = PadThemeState.shared
	
	var body: some View {
		switch padThemeState.theme {
		case .stroke, .stencil:
			PadStroke(
				padSize:        padSize,
				padText:        padText,
				padIndex:       padIndex,
				padDevice:      padDevice,
				padColor:       isPressed ? AppColors.WHITE_LIGHT : AppColors.WHITE,
				showDeviceName: showDeviceName,
				colorRegular:   AppColors.WHITE,
				colorLight:     AppColors.WHITE_LIGHT,
				colorBorder:    AppColors.WHITE,
				isPressed:      isPressed,
				isStroke:       padThemeState.theme == .stroke
			)
		default:
			ZStack {
				// Main BG Color
				HStack {
				}
				.frame(width: padSize - 4, height: padSize - 4)
				.background(
					RadialGradient(
						gradient: Gradient(colors: [
							AppColors.PAD_DARK_LIGHT,
							isPressed ? AppColors.PAD_DARK_LIGHT : AppColors.PAD_DARK
						]),
						center: .center,
						startRadius: 10,
						endRadius: 70
					)
				)
				.cornerRadius(0)
				.overlay(
					RoundedRectangle(cornerRadius: 6)
						.strokeBorder(
							LinearGradient(
								colors: [
									AppColors.PAD_DARK_SHADOW_LIGHT,
									AppColors.PAD_DARK_SHADOW_DARK
								],
								startPoint: .topLeading,
								endPoint: .bottomTrailing
							),
							lineWidth: isPressed ? 6 : 4
						)
				)
				// .Main BG Color
				
				// Pad Text
				VStack(alignment: .leading) {
					CText(
						text: ".\(padIndex)",
						size: UIDevice.current.userInterfaceIdiom == .pad ? 11 : 9,
						color: isPressed ? AppColors.PAD_DARK_TEXT_ON : AppColors.PAD_DARK_TEXT_OFF,
						weight: .bold
					)
					.frame(maxWidth: padSize, alignment: .leading)
					.glow(color: .white, radius: isPressed ? 16 : 0)
					
					Spacer()
					
					CText(
						text: padText,
						size: UIDevice.current.userInterfaceIdiom == .pad ? 12 : 9,
						color: isPressed ? AppColors.PAD_DARK_TEXT_ON : AppColors.PAD_DARK_TEXT_OFF,
						weight: .bold
					)
					.frame(maxWidth: padSize, alignment: .leading)
					.foregroundColor(.black)
					.glow(color: .white, radius: isPressed ? 16 : 0)
				}
				.padding(10)
				// .Pad Text
			}
			.cornerRadius(0)
			.frame(maxWidth: padSize, maxHeight: padSize)
			// Shadow
			.shadow(
				color: .black.opacity(
					isPressed ? 0 : 1
				),
				radius: 4,
				x: isPressed ? 0 : 4,
				y: isPressed ? 0 : 4
			)
		}
	}
}
