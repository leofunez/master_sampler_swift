//
//  DeviceButton.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/11/25.
//

import SwiftUI

struct DeviceButton: View {
	var text: String
	var size: CGFloat
	@Binding var color: Color
	var isOn: Bool
	var width: CGFloat
	var height: CGFloat
	var isDisabled: Bool
	
	@State private var colorCenter: Color = AppColors.GRAY
	@State private var colorMid: Color = AppColors.GRAY
	@State private var colorOuter: Color = AppColors.DARKER
	@State private var colorBorderTop: Color = .white.opacity(0.2)
	@State private var colorBorderBottom: Color = AppColors.DARK
	@State private var colorText: Color = .white
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	let deviceAlias: [String: String] = [
		"dv14": "Dev_1",
		"dv5" : "Dev_2",
		"dv55": "Dev_3",
		"dvj" : "Dev_4",
		"dv21": "Dev_5",
		"dvcl": "Dev_6",
		"dvcz": "Dev_7",
	]

	init(
		text: String,
		size: CGFloat = 10,
		color: Binding<Color>,
		isOn: Bool,
		width: CGFloat = 120,
		height: CGFloat = 34,
		isDisabled: Bool = false
	) {
		self.text = text
		self.size = size
		_color = color
		self.isOn = isOn
		self.width = width
		self.height = height
		self.isDisabled =  isDisabled
	}

	func getBgColors(_ color: Color = .gray) {
		switch color {
		case .orange:
			// ON
			colorText         = AppColors.DEV_TEXT_ON
			colorCenter       = AppColors.DEV_BG_CENTER_ON
			colorMid          = AppColors.DEV_BG_MID_ON
			colorOuter        = AppColors.DEV_BG_OUTER_ON
			colorBorderTop    = AppColors.DEV_BORDER_TOP_ON
			colorBorderBottom = AppColors.DEV_BORDER_BOTTOM_ON
		case .green:
			// ON
			colorCenter       = AppColors.DEV_BG_CENTER_GREEN
			colorMid          = AppColors.DEV_BG_MID_GREEN
			colorOuter        = AppColors.DEV_BG_OUTER_GREEN
			colorBorderTop    = AppColors.DEV_BORDER_TOP_GREEN
			colorBorderBottom = AppColors.DEV_BORDER_BOTTOM_GREEN
			colorText         = AppColors.DEV_TEXT_GREEN
		default:
			// OFF
			colorText         = AppColors.DEV_TEXT_OFF
			colorCenter       = AppColors.DEV_BG_CENTER_OFF
			colorMid          = AppColors.DEV_BG_MID_OFF
			colorOuter        = AppColors.DEV_BG_OUTER_OFF
			colorBorderTop    = AppColors.DEV_BORDER_TOP_OFF
			colorBorderBottom = AppColors.DEV_BORDER_BOTTOM_OFF
		}
	}
	
	var body: some View {
		VStack {
			Button(
				action:{},
				label: {
					CText(
						text: deviceAlias[text] ?? text,
						size: size,
						color: colorText,
						weight: .bold
					)
					.opacity(0.7)
				}
			)
			.disabled(isDisabled)
			.frame(width: width)
			.frame(maxWidth: width, maxHeight: isTablet ? height : 30)
			.buttonStyle(.plain)
			.background(
				// BG
				RoundedRectangle(cornerRadius: 4)
					.fill(RadialGradient(
						gradient: Gradient(
							colors: [
								colorCenter,
								colorMid,
								colorOuter
							]
						),
						center: .center,
						startRadius: 10,
						endRadius: isTablet ? 85 : 60
					))
			)
			.overlay(
				// Inner Border
				RoundedRectangle(cornerRadius: 4)
					.stroke(
						LinearGradient(
							colors: [colorBorderTop, colorBorderBottom],
							startPoint: .topLeading,
							endPoint: .bottomTrailing
						),
						lineWidth: 2
					)
			)
		}
		.padding(2)
		.overlay(
			// Outer Border
			RoundedRectangle(cornerRadius: 6)
				.stroke(
					.black.opacity(isOn ? 0.7 : 1),
					lineWidth: 2
				)
		)
		.shadow(
			color: .black.opacity(isOn ? 0 : 0.6),
			radius: 4, x: isOn ? 0 : 4, y: isOn ? 0 : 4
		)
		.onChange(of: isOn) { _ in
			if !isDisabled {
				getBgColors(isOn ? .gray : color)
			}
		}
		.onAppear() {
			getBgColors(isOn ? color : .gray)
		}
		.opacity(isDisabled ? 0.4 : 1)
	}
}
