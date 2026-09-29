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
			colorCenter = .yellow
			colorMid = AppColors.ORANGE_DARK
			colorOuter = .red
			
			colorBorderTop = AppColors.ORANGE_LIGHT
			colorBorderBottom = AppColors.ORANGE
			
			colorText = .black
		case .white:
			colorCenter = .white.opacity(0.9)
			colorMid = AppColors.GRAY_LIGHT.opacity(0.5)
			colorOuter = AppColors.GRAY
			
			colorBorderTop = .white.opacity(0.6)
			colorBorderBottom = .white.opacity(0.3)
			
			colorText = .black
		case .green:
			colorCenter = Color(hex: "#9BFFAD")
			colorMid = Color(hex: "#41D75D")
			colorOuter = Color(hex: "#15A22F")
			
			colorBorderTop = Color(hex: "#C8FFCE")
			colorBorderBottom = Color(hex: "#41D75D")
			
			colorText = .black
		default:
			colorCenter = AppColors.GRAY
			colorMid = AppColors.GRAY
			colorOuter = AppColors.DARKER
			
			colorBorderTop = .white.opacity(0.2)
			colorBorderBottom = AppColors.DARK
			
			colorText = .white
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
						lineWidth: 1
					)
			)
		}
		.padding(2)
		.overlay(
			// Outer Border
			RoundedRectangle(cornerRadius: 6)
				.stroke(
					.black.opacity(isOn ? 0.7 : 1),
					lineWidth: isOn ? 2 : 1
				)
		)
		.shadow(
			color: isOn
			? colorBorderTop.opacity(0.4)
			: .black.opacity(0.25),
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
