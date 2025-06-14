//
//  MiniButtons.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 19/04/25.
//

import SwiftUI

struct MiniButtons: View {
	var options: [String] = []
	var size: CGFloat = 13
	var isSmall: Bool = false
	
	@Binding var selectedOption: String
	
	let cornerRadius: CGFloat = 4
	
	var body: some View {
		HStack(spacing: 2) {
			ForEach(options, id: \.self) { option in
				VStack {
					Button(action: {
						selectedOption = option
					}, label: {
						CText(
							text: option,
							size: size,
							color: .white.opacity(selectedOption == option ? 1 : 0.9),
							weight: .regular
						)
						.glow(radius: selectedOption == option ? 14 : 0)
					})
					.buttonStyle(.plain)
					.padding(.horizontal, 16)
					.frame(maxHeight: 50)
					.background(
						selectedOption == option
						? AppColors.GRAY_DARK
						: AppColors.GRAY_DARK
					)
				}
			}
		}
		.cornerRadius(4)
	}
}

//struct MiniButtons_Previews: PreviewProvider {
//	static var previews: some View {
//		Text("aaa")
//	}
//}
