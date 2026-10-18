//
//  BankDoubleButton.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 20/11/25.
//

import SwiftUI

struct BankDoubleButton: View {
	var textA: String = ""
	var textB: String = ""
	var isActive: Bool = false

	@State var isActiveA: Bool = false
	@State var isActiveB: Bool = false
	@State var isDisabled: Bool = false

	@Binding var selectedBankOption: String
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	var width: CGFloat = 50
	var height: CGFloat = 30
	var hPadding: CGFloat = 12
	var color: Color = .gray

	var mapBanks: [String: String] = [
		"A": "Set 1",
		"B": "Set 2",
		"C": "Set 3",
		"D": "Set 4",
		"E": "Set 5",
		"F": "Set 6",
		"G": "Set 7",
		"H": "Set 8"
	]

	func toggleActive() {
		selectedBankOption = mapBanks[isActiveA ? textB : textA] ?? ""

		isActiveA = !isActiveA
		isActiveB = !isActiveB
	}

	func getSelectedBank() -> String {
		for (key, value) in mapBanks {
			if value == selectedBankOption {
				return key
			}
		}

		return ""
	}

	var body: some View {
		// Button
		VStack {
			Button(action: {
			}, label: {
				HStack(spacing: 2) {
					CText(
						text: textA,
						size: isTablet ? 14 : 12,
						color: .white,
						weight: .bold
					)
					.opacity(getSelectedBank() == textA ? 1 : 0.2)
					.glow(color: .white, radius: (isActive && isActiveA) ? 16 : 0)

					CText(
						text: "-",
						size: isTablet ? 12 : 10,
						color: .white,
						weight: .bold
					)
					.opacity(0.3)

					CText(
						text: textB,
						size: isTablet ? 14 : 12,
						color: .white,
						weight: .bold
					)
					.opacity((getSelectedBank() == textB) ? 1 : 0.2)
					.glow(color: .white, radius: (isActive && isActiveB) ? 16 : 0)
				}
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
								isActive ? AppColors.MINI_BORDER_ON : AppColors.MINI_BORDER_OFF,
								isActive ? AppColors.MINI_BORDER_ON : AppColors.MINI_BORDER_OFF,
							],
							startPoint: .topLeading,
							endPoint: .bottomTrailing
						),
						lineWidth: 2
					)
			)
			.simultaneousGesture(
				TapGesture()
					.onEnded { _ in
						toggleActive()
					}
			)
			.onChange(of: isActive) { pressed in
				// When pad bank change reset to first position the inactive ones
				if (pressed && !isActive) {
					isActiveA = true
					isActiveB = false
				} else if (!pressed && isActive) {
					isActiveA = false
					isActiveB = true
				}
			}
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
