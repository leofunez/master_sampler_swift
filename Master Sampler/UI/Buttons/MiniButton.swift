//
//  MiniButton.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 10/04/25.
//

import SwiftUI

struct MiniButton: View {
	var text: String
	var size: CGFloat = 10
	var iconName: String = ""
	var colorOn: Color = AppColors.ORANGE
	var buttonWidth: CGFloat = 50
	
	let cornerRadius: CGFloat = 4
	
	@State private var isActive: Bool = false
	@Binding var isOn: Bool

	var body: some View {
		// Button
		VStack {
			Button(action: {
			}, label: {
				CText(
					text: text,
					size: 10,
					color: isActive ? colorOn : .white,
					weight: .regular
				)
			})
			.frame(maxWidth: buttonWidth)
			.buttonStyle(.plain)
			.padding(.horizontal, 14)
			.padding(.vertical, 10)
			// .frame(maxHeight: 40)
			.background(
				RoundedRectangle(cornerRadius: 4)
					.fill(AppColors.DARKER)
			)
			.overlay(
				// Inner Border
				RoundedRectangle(cornerRadius: 4)
					.stroke(
						LinearGradient(
							colors: [
								isActive
								? AppColors.DARKEST.opacity(0)
								: .white.opacity(0.1),
								AppColors.DARKEST.opacity(0.7)
							],
							startPoint: .topLeading,
							endPoint: .bottomTrailing
						),
						lineWidth: 1
					)
			)
			.simultaneousGesture(
				DragGesture(minimumDistance: 0)
					.onChanged { _ in
					}
					.onEnded { _ in
						isOn = !isOn
						isActive = !isActive
					}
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
			color: isActive ? Color.clear : .black.opacity(0.25),
			radius: 4, x: 4, y: 4
		)
		// .Button
	}
}
