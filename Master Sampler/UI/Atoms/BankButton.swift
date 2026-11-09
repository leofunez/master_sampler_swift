//
//  BankButton.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/11/25.
//

import SwiftUI

struct BankButton: View {
	var text: String = ""
	var isActive: Bool = false
	var isDisabled: Bool = false
	var width: CGFloat = 50
	var height: CGFloat = 30
	var color: Color = .gray
	var symbol: String?

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	var activeBorderColor: Color {
		switch (color) {
		case .green:
			return AppColors.MINI_GREEN_ON
		default:
			return AppColors.MINI_BORDER_ON
		}
	}

	var activeTextColor: Color {
		switch (color) {
		case .green:
			return AppColors.MINI_GREEN_ON
		default:
			return AppColors.MINI_TEXT_ON
		}
	}

	var body: some View {
		// Button
		VStack {
			Button(action: {
			}, label: {
				ZStack {
					if (symbol != nil) {
						Image(systemName: symbol ?? "")
							.font(.system(size: isiPad ? 20 : 15))
							.foregroundStyle(isActive ? activeTextColor : AppColors.MINI_TEXT_OFF)
					} else {
						CText(
							text: text,
							size: isiPad ? 14 : 12,
							color: isActive ? activeTextColor : AppColors.MINI_TEXT_OFF,
							weight: .bold
						)
					}
				}
				.glow(color: .white, radius: isActive ? 16 : 0)
			})
			.frame(height: height)
			.frame(maxWidth: width)
			.buttonStyle(.plain)
			.background(
				RoundedRectangle(cornerRadius: 6)
					.fill(
						RadialGradient(
							colors: [
								AppColors.MINI_BG_INNER_OFF,
								AppColors.MINI_BG_OUTER_OFF
							],
							center: .center,
							startRadius: 10,
							endRadius: 30
						)
					)
			)
			.overlay(
				// Inner Border
				RoundedRectangle(cornerRadius: 4)
					.stroke(
						LinearGradient(
							colors: [
								isActive ? activeBorderColor : AppColors.MINI_BORDER_OFF,
								isActive ? activeBorderColor : AppColors.MINI_BORDER_OFF,
							],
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
					.black.opacity(0.7),
					lineWidth: 2
				)
		)
		.shadow(
			color: .black.opacity(isActive ? 0 : 0.6),
			radius: 4, x: isActive ? 0 : 4, y: isActive ? 0 : 4
		)
		.opacity(isDisabled ? 0.4 : 1)
		// .Button
	}
}
