//
//  PadSolid.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI

struct PadSolid: View {
	var padSize: CGFloat = 100
	var padText: String
	var padIndex: String
	var padDevice: DeviceModel
	var showDeviceName: Bool = false
	var colorText: Color
	var colorRegular: Color
	var colorLight: Color
	var colorBorder: Color
	var isPressed: Bool
	
	private let darkColor: Color = AppColors.DARK
	private let darkerColor: Color = AppColors.DARKER
	private let padRadius: CGFloat = 6
	private let innerBgSize: CGFloat = 90
	
	var body: some View {
		ZStack {
			// 1. Device Border
			RoundedRectangle(cornerRadius: padRadius - 2)
				.fill(isPressed ? colorLight : colorBorder)
				.shadow(
					color: .black.opacity(
						isPressed ? 0 : 1
					),
					radius: 4,
					x: isPressed ? 0 : 4,
					y: isPressed ? 0 : 4
				)
			
			// 3. Center BG
			RoundedRectangle(cornerRadius: padRadius - (isPressed ? 4 : 2))
				.fill(
					RadialGradient(
						gradient: Gradient(colors: [
							colorLight,
							isPressed ? colorLight : colorRegular
						]),
						center: .center,
						startRadius: isPressed ? 15 : 10,
						endRadius: isPressed ? 60 : 70
					)
				)
				.frame(
					width: padSize - (isPressed ? 14 : 10),
					height: padSize - (isPressed ? 14 : 10)
				)
			
			// 4. Text
			VStack {
				CText(
					text: ".\(padIndex)",
					size: UIDevice.current.userInterfaceIdiom == .pad ? 11 : 9,
					color: colorText,
					weight: .bold
				)
				.frame(maxWidth: padSize, alignment: .leading)
				
				Spacer()

				HStack {
					CText(
						text: padText,
						size: UIDevice.current.userInterfaceIdiom == .pad ? 12 : 9,
						color: colorText,
						weight: .bold
					)

					Spacer()
				}
			}
			.padding(.vertical, 10)
			.padding(.horizontal, 12)
		}
		.frame(width: padSize - 2, height: padSize - 2)
	}
}
