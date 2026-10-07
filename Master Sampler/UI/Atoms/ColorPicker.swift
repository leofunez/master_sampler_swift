//
//  ColorPIcker.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 7/10/26.
//

import SwiftUI

struct ColorPicker: View {
	var color: Color
	var isSelected: Bool
	
	private let size: CGFloat = 30

	var body: some View {
		ZStack {
			RoundedRectangle(cornerRadius: 4)
				.fill(color)
				.frame(width: size, height: size)
			
			RoundedRectangle(cornerRadius: 6)
				.stroke(AppColors.DARKEST, lineWidth: 2)
				.frame(width: size + 4, height: size + 4)
			
			RoundedRectangle(cornerRadius: 8)
				.stroke(isSelected ? AppColors.WHITE_LIGHT : AppColors.GRAY.opacity(0.6), lineWidth: 3)
				.frame(width: size + 10, height: size + 10)
				//.glow(color: AppColors.WHITE_LIGHT, radius: isSelected ? 12 : 0)
		}
		.frame(width: size + 12, height: size + 12)
	}
}
