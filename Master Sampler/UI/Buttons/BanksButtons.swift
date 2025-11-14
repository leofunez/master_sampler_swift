//
//  BanksButtons.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/11/25.
//

import SwiftUI

struct BanksButtons: View {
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
					
					BankButton(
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
