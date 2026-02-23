//
//  BanksButtons.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/11/25.
//

import SwiftUI

struct BanksButtons: View {
	var options: [String] = []
	var buttonWidth: CGFloat

	@Binding var selectedDevice: DeviceModel
	@Binding var selectedOption: String
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	@State var widthView: CGFloat = 0
	@State var heightButton: CGFloat = 0
	
	func getBankButtonText(_ option: String) -> String {
		switch option {
		case "Set 1":
			return "A"
		case "Set 2":
			return "B"
		case "Set 3":
			return "C"
		case "Set 4":
			return "D"
		case "Set 5":
			return "E"
		default:
			return ""
		}
	}
	
	func setWith() {
		heightButton = isTablet ? 40 : 30
		
		let totalSpacing: CGFloat = 5 * (selectedDevice == .maker ? 4 : 5)
		widthView = buttonWidth * (selectedDevice == .maker ? 4 : 5) - totalSpacing
	}

	var body: some View {
		VStack(spacing: isTablet ? 5 : 2) {
			BlockTitle(text: "Pad Bank")
			
			// Preset Banks
			if (selectedDevice != .maker) {
				HStack(spacing: isTablet ? 12 : 5) {
					ForEach(options, id: \.self) { option in
						let isActive = selectedOption == option

						BankButton(
							text: getBankButtonText(option),
							isActive: isActive,
							width: buttonWidth,
							height: heightButton
						)
						.simultaneousGesture(
							DragGesture(minimumDistance: 0)
								.onEnded { _ in
									selectedOption = option
								}
						)
					}
				}
				.frame(width: widthView, height: heightButton)
			// .Preset Banks
			} else {
			// Maker Banks
				HStack(spacing: isTablet ? 12 : 5) {
					BankDoubleButton(
						textA: "A",
						textB: "E",
						isActive: (selectedOption == "Set 1" || selectedOption == "Set 5"),
						selectedBankOption: $selectedOption,
						width: buttonWidth,
						height: heightButton
					)

					BankDoubleButton(
						textA: "B",
						textB: "F",
						isActive: (selectedOption == "Set 2" || selectedOption == "Set 6"),
						selectedBankOption: $selectedOption,
						width: buttonWidth,
						height: heightButton
					)

					BankDoubleButton(
						textA: "C",
						textB: "G",
						isActive: (selectedOption == "Set 3" || selectedOption == "Set 7"),
						selectedBankOption: $selectedOption,
						width: buttonWidth,
						height: heightButton
					)

					BankDoubleButton(
						textA: "D",
						textB: "H",
						isActive: (selectedOption == "Set 4" || selectedOption == "Set 8"),
						selectedBankOption: $selectedOption,
						width: buttonWidth,
						height: heightButton
					)
				}
				.frame(width: widthView, height: heightButton)
			// Maker Banks
			}
		}
		.frame(width: widthView)
		.padding(.bottom, 3)
		.onChange(of: selectedDevice) { _ in
			setWith()
		}
		.onAppear() {
			setWith()
		}
	}
}
