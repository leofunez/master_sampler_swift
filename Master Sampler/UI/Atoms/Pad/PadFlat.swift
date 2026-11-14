//
//  PadFlat.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 12/11/26.
//

import SwiftUI

struct PadFlat: View {
	var padSize: CGFloat = 100
	var padText: String
	var padIndex: String
	var padDevice: DeviceModel
	var showDeviceName: Bool = false
	var isPressed: Bool

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	// Device pill color by device
	private var deviceDotColor: Color {
		switch padDevice {
		case .dv14:  return AppColors.GREEN
		case .dv5:   return AppColors.ORANGE
		case .dv55:  return AppColors.WHITE
		case .dvj:   return AppColors.BLUE
		case .dvcl:  return AppColors.PURPLE
		case .dv21:  return AppColors.YELLOW
		case .dvcz:  return AppColors.RED
		case .maker: return AppColors.GRAY
		}
	}
	private var deviceDotLightColor: Color {
		switch padDevice {
		case .dv14:  return AppColors.GREEN_LIGHT
		case .dv5:   return AppColors.ORANGE_LIGHT
		case .dv55:  return AppColors.WHITE_LIGHT
		case .dvj:   return AppColors.BLUE_LIGHT
		case .dvcl:  return AppColors.PURPLE_LIGHT
		case .dv21:  return AppColors.YELLOW_LIGHT
		case .dvcz:  return AppColors.RED_LIGHT
		case .maker: return AppColors.GRAY_LIGHT
		}
	}

	// Custom shape: rounded rectangle with top-right corner diagonally cut
	struct FlatPadShape: Shape {
		var cornerRadius: CGFloat = 12
		var cutSize: CGFloat = 16

		func path(in rect: CGRect) -> Path {
			var path = Path()
			let w = rect.width
			let h = rect.height
			let r = cornerRadius
			let c = cutSize

			// Top-left corner
			path.move(to: CGPoint(x: r, y: 0))
			// Top edge to cut start
			path.addLine(to: CGPoint(x: w - c, y: 0))
			// Diagonal cut
			path.addLine(to: CGPoint(x: w, y: c))
			// Right edge down
			path.addLine(to: CGPoint(x: w, y: h - r))
			// Bottom-right corner
			path.addArc(center: CGPoint(x: w - r, y: h - r), radius: r,
						startAngle: .zero, endAngle: .degrees(90), clockwise: false)
			// Bottom edge
			path.addLine(to: CGPoint(x: r, y: h))
			// Bottom-left corner
			path.addArc(center: CGPoint(x: r, y: h - r), radius: r,
						startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
			// Left edge up
			path.addLine(to: CGPoint(x: 0, y: r))
			// Top-left corner
			path.addArc(center: CGPoint(x: r, y: r), radius: r,
						startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)

			path.closeSubpath()
			return path
		}
	}

	var body: some View {
		ZStack {
			// Main background with cut corner
			FlatPadShape(cornerRadius: 4, cutSize: 16)
				.fill(
					LinearGradient(
						colors: [
							isPressed ? AppColors.PAD_DARK : AppColors.DARKER,
							isPressed ? AppColors.PAD_DARK_LIGHT : AppColors.PAD_DARK
						],
						startPoint: .top,
						endPoint: .bottom
					)
				)
				// Inner shine border
				.overlay(
					FlatPadShape(cornerRadius: 2, cutSize: 16)
						.stroke(
							LinearGradient(
								colors: [AppColors.GRAY, AppColors.DARK],
								startPoint: .topLeading,
								endPoint: .bottomTrailing
							),
							lineWidth: 2
						)
				)
				.padding(1)
				// Outer dark border
				.overlay(
					FlatPadShape(cornerRadius: 1, cutSize: 16)
						.stroke(
							AppColors.DARKEST,
							lineWidth: 2
						)
				)
			
			VStack {
				HStack {
					// Index
					CText(
						text: ".\(padIndex)",
						size: isiPad ? 11 : 9,
						color: isPressed ? AppColors.PAD_DARK_TEXT_ON : AppColors.PAD_DARK_TEXT_OFF,
						weight: .bold
					)
					
					Spacer()

					// Led pill device
					RoundedRectangle(cornerRadius: 8)
						.fill(deviceDotLightColor)
						.frame(width: 8, height: 3)
						.shadow(color: deviceDotColor, radius: isPressed ? 2 : 3)
						.shadow(color: deviceDotColor.opacity(isPressed ? 1 : 0.6), radius: isPressed ? 4 : 6)
						.shadow(color: deviceDotColor.opacity(isPressed ? 1 : 0.4), radius: isPressed ? 8 : 9)
						.shadow(color: deviceDotColor.opacity(isPressed ? 0.6 : 0.3), radius: isPressed ? 10 : 12)
						.offset(x: -10, y: 8)
						.rotationEffect(.degrees(45))
				}
				.frame(maxWidth: .infinity, alignment: .leading)
				.padding(.top, 10)
				.padding(.leading, 12)

				Spacer()

				HStack {
					CText(
						text: padText,
						size: isiPad ? 12 : 9,
						color: isPressed ? AppColors.PAD_DARK_TEXT_ON : AppColors.PAD_DARK_TEXT_OFF,
						weight: .bold
					)
					Spacer()
				}
				.padding(.bottom, 10)
				.padding(.leading, 12)
			}
		}
		.frame(width: padSize - 2, height: padSize - 2)
	}
}
