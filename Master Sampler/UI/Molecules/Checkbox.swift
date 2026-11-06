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
	
	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	var body: some View {
		HStack (spacing: 5) {
			Image(systemName: isActive ? "checkmark.circle" : "circle")
				.foregroundColor(isActive ? AppColors.GREEN : AppColors.DARK_TEXT)
				.font(
					.system(
						size: isiPad ? 19 : 17,
						weight: .medium
					)
				)
			
			CText(
				text: text,
				size: isiPad ? 12 : 10,
				color: AppColors.WHITE,
				weight: .medium
			)
		}
	}
}
