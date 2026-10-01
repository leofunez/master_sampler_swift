//
//  Checkbox.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI

struct Checkbox: View {
	var text: String
	var isActive: Bool = false
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	var body: some View {
		HStack (spacing: 5) {
			Image(systemName: isActive ? "checkmark.circle" : "circle")
				.foregroundColor(isActive ? AppColors.GREEN : AppColors.DARK_TEXT)
				.font(
					.system(
						size: isTablet ? 19 : 17,
						weight: .medium
					)
				)
			
			CText(
				text: text,
				size: isTablet ? 12 : 10,
				color: AppColors.WHITE,
				weight: .medium
			)
		}
	}
}
