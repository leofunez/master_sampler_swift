//
//  BanksButtons.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/11/25.
//

import SwiftUI

struct BanksButtons: View {
	var options: [String] = []

	@Binding var selectedDevice: DeviceModel
	@Binding var selectedOption: String
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	@State var widthBlockTitle: CGFloat = 0
	@State var widthBlockTitleIphone: CGFloat = 0
	@State var widthBlockTitleIpad: CGFloat = 0
	@State var heightButton: CGFloat = 0
	@State var paddingButton: CGFloat = 0
	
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
		if (selectedDevice != .maker) {
			widthBlockTitle = isTablet ? 295 : 295
		} else {
			widthBlockTitle = 230
		}

		heightButton = isTablet ? 48 : 30
		paddingButton = isTablet ? 28 : 22
	}

	var body: some View {
		VStack(alignment: .center, spacing: 0) {
			BlockTitle(text: "Pad Bank")
				.frame(width: widthBlockTitle)
			
			// Preset Banks
			if (selectedDevice != .maker) {
				HStack(spacing: 5) {
					ForEach(options, id: \.self) { option in
						let isActive = selectedOption == option

						BankButton(
							text: getBankButtonText(option),
							isActive: isActive,
							height: heightButton,
							hPadding: paddingButton
						)
						.simultaneousGesture(
							DragGesture(minimumDistance: 0)
								.onEnded { _ in
									selectedOption = option
								}
						)
					}
				}
				.frame(width: isTablet ? 295 : 300)
			// .Preset Banks
			} else {
			// Maker Banks
				HStack(spacing: 5) {
					BankDoubleButton(
						textA: "A",
						textB: "E",
						isActive: (selectedOption == "Set 1" || selectedOption == "Set 5"),
						selectedBankOption: $selectedOption,
						height: heightButton,
						hPadding: paddingButton
					)

					BankDoubleButton(
						textA: "B",
						textB: "F",
						isActive: (selectedOption == "Set 2" || selectedOption == "Set 6"),
						selectedBankOption: $selectedOption,
						height: heightButton,
						hPadding: paddingButton
					)

					BankDoubleButton(
						textA: "C",
						textB: "G",
						isActive: (selectedOption == "Set 3" || selectedOption == "Set 7"),
						selectedBankOption: $selectedOption,
						height: heightButton,
						hPadding: paddingButton
					)

					BankDoubleButton(
						textA: "D",
						textB: "H",
						isActive: (selectedOption == "Set 4" || selectedOption == "Set 8"),
						selectedBankOption: $selectedOption,
						height: heightButton,
						hPadding: paddingButton
					)
				}
				.frame(width: isTablet ? 295 : 235)
			// Maker Banks
			}
		}
		.padding(.bottom, 3)
		.onChange(of: selectedDevice) { _ in
			setWith()
		}
		.onAppear() {
			setWith()
		}
	}
}
