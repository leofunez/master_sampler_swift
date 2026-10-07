//
//  backgroundColorResolver.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 3/10/26.
//

import SwiftUI

func resolveBackgroundColor(_ background: BackgroundColorEnum) -> AnyShapeStyle {
	switch background {
	case .dark:
		return AnyShapeStyle(AppColors.BG_DARK)
	case .gray:
		return AnyShapeStyle(AppColors.BG_GRAY)
	case .silver:
		return AnyShapeStyle(AppColors.BG_SILVER)
	case .white:
		return AnyShapeStyle(AppColors.BG_WHITE)
	case .golden:
		return AnyShapeStyle(AppColors.BG_GOLDEN)
	case .army:
		return AnyShapeStyle(AppColors.BG_ARMI)
	case .red:
		return AnyShapeStyle(AppColors.BG_RED)
	case .aqua:
		return AnyShapeStyle(AppColors.BG_AQUA)
	case .neon1:
		let gradient = LinearGradient(
			colors: [AppColors.BG_NEON_1, AppColors.BG_NEON_1, AppColors.BG_NEON_2],
			startPoint: .top,
			endPoint: .bottom
		)
		return AnyShapeStyle(gradient)
	case .neon2:
		let gradient = LinearGradient(
			colors: [AppColors.BG_NEON_2, AppColors.BG_NEON_2, AppColors.BG_NEON_1],
			startPoint: .top,
			endPoint: .bottom
		)
		return AnyShapeStyle(gradient)
	case .neon3:
		let gradient = LinearGradient(
			colors: [AppColors.BG_NEON_3, AppColors.BG_NEON_3, AppColors.BG_NEON_4],
			startPoint: .top,
			endPoint: .bottom
		)
		return AnyShapeStyle(gradient)
	case .neon4:
		let gradient = LinearGradient(
			colors: [AppColors.BG_NEON_4, AppColors.BG_NEON_4, AppColors.BG_NEON_3],
			startPoint: .top,
			endPoint: .bottom
		)
		return AnyShapeStyle(gradient)
	case .neon5:
		let gradient = LinearGradient(
			colors: [AppColors.BG_NEON_5, AppColors.BG_NEON_5, AppColors.ORANGE],
			startPoint: .top,
			endPoint: .bottom
		)
		return AnyShapeStyle(gradient)
	case .neon6:
		let gradient = LinearGradient(
			colors: [AppColors.BG_NEON_6, AppColors.BLUE_NEON],
			startPoint: .top,
			endPoint: .bottom
		)
		return AnyShapeStyle(gradient)
	}
}
