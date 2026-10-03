//
//  padColorResolver.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 3/10/26.
//

import SwiftUI

func resolvePadStyleColors(
	device: DeviceModel,
	style: PadColorStyleEnum
) -> (regular: Color, light: Color, border: Color) {
	switch (device, style) {
	// DV14
	case (.dv14, .original):
		return (
			AppColors.GREEN,
			AppColors.GREEN_LIGHT,
			AppColors.GREEN_BORDER
		)
	case (.dv14, .neon):
		return (
			AppColors.GREEN_NEON,
			AppColors.GREEN_NEON_LIGHT,
			AppColors.GREEN_NEON_BORDER
		)
	case (.dv14, .vivid):
		return (
			AppColors.GREEN_VIVID_OUT,
			AppColors.GREEN_VIVID_IN,
			AppColors.GREEN_VIVID_BORDER
		)
		
	// DV5
	case (.dv5, .original):
		return (
			AppColors.ORANGE,
			AppColors.ORANGE_LIGHT,
			AppColors.ORANGE_BORDER
		)
	case (.dv5, .neon):
		return (
			AppColors.ORANGE_NEON,
			AppColors.ORANGE_NEON_LIGHT,
			AppColors.ORANGE_NEON_BORDER
		)
	case (.dv5, .vivid):
		return (
			AppColors.ORANGE_VIVID_OUT,
			AppColors.ORANGE_VIVID_IN,
			AppColors.ORANGE_VIVID_BORDER
		)
		
	// DV55
	case (.dv55, .original):
		return (
			AppColors.WHITE,
			AppColors.WHITE_LIGHT,
			AppColors.WHITE_BORDER
		)
	case (.dv55, .neon):
		return (
			AppColors.WHITE_NEON,
			AppColors.WHITE_NEON_LIGHT,
			AppColors.WHITE_NEON_BORDER
		)
	case (.dv55, .vivid):
		return (
			AppColors.WHITE_VIVID_OUT,
			AppColors.WHITE_VIVID_IN,
			AppColors.WHITE_VIVID_BORDER
		)
		
	// DVJ
	case (.dvj, .original):
		return (
			AppColors.BLUE,
			AppColors.BLUE_LIGHT,
			AppColors.BLUE_BORDER
		)
	case (.dvj, .neon):
		return (
			AppColors.BLUE_NEON,
			AppColors.BLUE_NEON_LIGHT,
			AppColors.BLUE_NEON_BORDER
		)
	case (.dvj, .vivid):
		return (
			AppColors.BLUE_VIVID_OUT,
			AppColors.BLUE_VIVID_IN,
			AppColors.BLUE_VIVID_BORDER
		)
		
	// DV21
	case (.dv21, .original):
		return (
			AppColors.YELLOW,
			AppColors.YELLOW_LIGHT,
			AppColors.YELLOW_BORDER
		)
	case (.dv21, .neon):
		return (
			AppColors.YELLOW_NEON,
			AppColors.YELLOW_NEON_LIGHT,
			AppColors.YELLOW_NEON_BORDER
		)
	case (.dv21, .vivid):
		return (
			AppColors.YELLOW_VIVID_OUT,
			AppColors.YELLOW_VIVID_IN,
			AppColors.YELLOW_VIVID_BORDER
		)
		
	// DVCZ
	case (.dvcz, .original):
		return (
			AppColors.RED,
			AppColors.RED_LIGHT,
			AppColors.RED_BORDER
		)
	case (.dvcz, .neon):
		return (
			AppColors.RED_NEON,
			AppColors.RED_NEON_LIGHT,
			AppColors.RED_NEON_BORDER
		)
	case (.dvcz, .vivid):
		return (
			AppColors.RED_VIVID_OUT,
			AppColors.RED_VIVID_IN,
			AppColors.RED_VIVID_BORDER
		)
		
	// DVCL
	case (.dvcl, .original):
		return (
			AppColors.PURPLE,
			AppColors.PURPLE_LIGHT,
			AppColors.PURPLE_BORDER
		)
	case (.dvcl, .neon):
		return (
			AppColors.PURPLE_NEON,
			AppColors.PURPLE_NEON_LIGHT,
			AppColors.PURPLE_NEON_BORDER
		)
	case (.dvcl, .vivid):
		return (
			AppColors.PURPLE_VIVID_OUT,
			AppColors.PURPLE_VIVID_IN,
			AppColors.PURPLE_VIVID_BORDER
		)
		
	default:
		switch style {
		case .neon:
			return (
				AppColors.RED_NEON,
				AppColors.RED_NEON_LIGHT,
				AppColors.RED_NEON_BORDER
			)
		case .vivid:
			return (
				AppColors.RED_PASTEL,
				AppColors.RED_PASTEL_LIGTH,
				AppColors.RED_PASTEL_BORDER
			)
		case .original:
			return (
				AppColors.RED,
				AppColors.RED_LIGHT,
				AppColors.RED_BORDER
			)
		case .dark:
			return (
				AppColors.PAD_DARK,
				AppColors.PAD_DARK_LIGHT,
				AppColors.PAD_DARK_SHADOW_LIGHT
			)
		}
	}
}
