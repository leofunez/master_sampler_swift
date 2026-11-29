//
//  PadFlatStencil.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 28/11/26.
//

import SwiftUI

struct PadFlatStencil: View {
	var padSize: CGFloat = 100
	var padText: String
	var padIndex: String
	var padDevice: DeviceModel
	var padColor: Color = AppColors.GREEN
	var showDeviceName: Bool = false
	var colorRegular: Color
	var colorLight: Color
	var colorBorder: Color
	var isPressed: Bool
	
	private let darkColor: Color = AppColors.DARK
	private let darkerColor: Color = AppColors.DARKER
	private let padRadius: CGFloat = 6
	private let innerBgSize: CGFloat = 90
	
	var isiPad: Bool {
		DeviceState.shared.isiPad
	}
	
	var body: some View {
		ZStack {
			// 1. Device Border
			RoundedRectangle(cornerRadius: 2)
				.fill(isPressed ? colorRegular : colorLight)
			
			// 2. Cross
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
			
			// 3. Center BG
			RoundedRectangle(cornerRadius: 2)
				.fill(
					RadialGradient(
						colors: [
							isPressed ? AppColors.PAD_DARK_LIGHT : AppColors.PAD_DARK,
							AppColors.DARKEST
						],
						center: .center,
						startRadius: 0,
						endRadius: isPressed ? 60 : 40
					)
				)
				.frame(
					width: padSize - (isPressed ? 15 : 13),
					height: padSize - (isPressed ? 15 : 13)
				)
			
			// 4. Text
			VStack {
				CText(
					text: ".\(padIndex)",
					size: isiPad ? 10 : 9,
					color: isPressed ? AppColors.PAD_DARK_TEXT_ON : AppColors.PAD_DARK_TEXT_OFF,
					weight: .bold
				)
				.frame(maxWidth: padSize, alignment: .leading)
				.glow(color: .white, radius: isPressed ? 16 : 0)
				
				Spacer()
				
				HStack {
					CText(
						text: padText,
						size: isiPad ? 10 : 9,
						color: isPressed ? AppColors.PAD_DARK_TEXT_ON : AppColors.PAD_DARK_TEXT_OFF,
						weight: .bold
					)
					.glow(color: .white, radius: isPressed ? 16 : 0)
					
					Spacer()
				}
			}
			.padding(14) // Adjust the text inside the pad
		}
		.overlay(
			RoundedRectangle(cornerRadius: 2)
				.strokeBorder(AppColors.DARKEST, lineWidth: 2)
		)
		.frame(width: padSize - 2, height: padSize - 2)
	}
}
