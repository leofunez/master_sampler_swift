//
//  SetsButtons.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 25/04/25.
//

import SwiftUI

struct SetButton: View {
	var text: String = ""
	var isActive: Bool = false
	var isDisabled: Bool = false
	var height: CGFloat = 30
	var hPadding: CGFloat = 12
	var color: Color = .gray
	
	// Tablet
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	var body: some View {
		// Button
		VStack {
			Button(action: {
			}, label: {
				CText(
					text: text,
					size: isTablet ? 14 : 12,
					color: isActive ? .white : .white,
					weight: .bold
				)
				.opacity(isActive ? 1 : 0.3)
				.glow(color: .white, radius: isActive ? 16 : 0)
			})
			.frame(height: height)
			.buttonStyle(.plain)
			.padding(.horizontal, hPadding)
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
			color: .black.opacity(0.6),
			radius: 4, x: 4, y: 4
		)
		.opacity(isDisabled ? 0.4 : 1)
		// .Button
	}
}

struct SetsButtons: View {
	var options: [String] = []
	
	@Binding var selectedOption: String
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	func getSetButtonText(_ option: String) -> String {
		switch option {
		case "Set 1":
			return "A"
		case "Set 2":
			return "B"
		case "Set 3":
			return "C"
		case "Set 4":
			return "D"
		default:
			return ""
		}
	}
	
	var body: some View {
		VStack(alignment: .center, spacing: 0) {
			BlockTitle(text: "Pad Bank")
				.frame(width: isTablet ? 290 : 230)
			
			HStack(spacing: 5) {
				ForEach(options, id: \.self) { option in
					let isActive = selectedOption == option
					
					SetButton(
						text: getSetButtonText(option),
						isActive: isActive,
						height: isTablet ? 48 : 30,
						hPadding: isTablet ? 28 : 22
					)
					.simultaneousGesture(
						DragGesture(minimumDistance: 0)
							.onEnded { _ in
								selectedOption = option
							}
					)
				}
			}
			.frame(width: isTablet ? 295 : 235)
		}
	}
}
