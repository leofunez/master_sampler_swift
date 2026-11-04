//
//  PadStroke.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI

struct PadStroke: View {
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
	var isStroke: Bool = false
	
	private let darkColor: Color = AppColors.DARK
	private let darkerColor: Color = AppColors.DARKER
	private let padRadius: CGFloat = 6
	private let innerBgSize: CGFloat = 90
	
	var body: some View {
		ZStack {
			// 1. Device Border
			RoundedRectangle(cornerRadius: padRadius - 2)
				.fill(isPressed ? colorLight : colorRegular)
				.shadow(
					color: .black.opacity(
						isPressed ? 0 : 1
					),
					radius: 4,
					x: isPressed ? 0 : 4,
					y: isPressed ? 0 : 4
				)
			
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
			RoundedRectangle(cornerRadius: padRadius - (isPressed ? 2 : 1))
				.fill(
					RadialGradient(
						colors: [darkColor, darkerColor],
						center: .center,
						startRadius: 0,
						endRadius: isPressed ? 60 : 40
					)
				)
				.frame(
					width: padSize - (
						isPressed
						? (!isStroke ? 14 : 12)
						: (!isStroke ? 10 : 6)
					),
					height: padSize - (
						isPressed
						? (!isStroke ? 14 : 12)
						: (!isStroke ? 10 : 6)
					)
				)
			
			// 4. Text
			VStack {
				CText(
					text: ".\(padIndex)",
					size: UIDevice.current.userInterfaceIdiom == .pad ? 11 : 9,
					color: isPressed ? AppColors.PAD_DARK_TEXT_ON : AppColors.PAD_DARK_TEXT_OFF,
					weight: .bold
				)
				.frame(maxWidth: padSize, alignment: .leading)
				.glow(color: .white, radius: isPressed ? 16 : 0)
				
				Spacer()
				
				HStack {
					CText(
						text: padText,
						size: UIDevice.current.userInterfaceIdiom == .pad ? 12 : 9,
						color: isPressed ? AppColors.PAD_DARK_TEXT_ON : AppColors.PAD_DARK_TEXT_OFF,
						weight: .bold
					)
					.glow(color: .white, radius: isPressed ? 16 : 0)
					
					Spacer()
				}
			}
			.padding(!isStroke ? 14 : 12) // Adjust the text inside the pad
		}
		.frame(width: padSize - 2, height: padSize - 2)
	}
}
