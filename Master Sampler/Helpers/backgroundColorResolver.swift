//
//  backgroundColorResolver.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 3/10/26.
//

import SwiftUI

func resolveBackgroundColor(_ background: BackgroundColorEnum) -> Color {
	switch background {
	case .dark:
		return AppColors.BG_DARK
	case .gray:
		return AppColors.BG_GRAY
	case .silver:
		return AppColors.BG_SILVER
	case .white:
		return AppColors.BG_WHITE
	case .golden:
		return AppColors.BG_GOLDEN
	case .army:
		return AppColors.BG_ARMI
	case .red:
		return AppColors.BG_RED
	case .aqua:
		return AppColors.BG_AQUA
	case .neon1:
		return AppColors.BG_NEON_1
	case .neon2:
		return AppColors.BG_NEON_2
	case .neon3:
		return AppColors.BG_NEON_3
	}
}
