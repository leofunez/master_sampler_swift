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

	// Tablet
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	var body: some View {
		// Button
		VStack {
			Button(action: {
			}, label: {
				ZStack {
					if (symbol != nil) {
						Image(systemName: symbol ?? "")
							.font(.system(size: isTablet ? 20 : 15))
							.foregroundStyle(.white)
					} else {
						CText(
							text: text,
							size: isTablet ? 14 : 12,
							color: .white,
							weight: .bold
						)
					}
				}
				.opacity(isActive ? 1 : 0.3)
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
								AppColors.BLACK,
								AppColors.BLACK_DARKER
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
								isActive ? .white.opacity(0.7) : .white.opacity(0.2),
								isActive ? .white.opacity(0.7) : .white.opacity(0.2),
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
