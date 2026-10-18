//
//  BlockTitle.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 11/04/25.
//

import SwiftUI

struct BlockTitle: View {
	var text: String = "Auxiliaries"

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	// Background visual theme (Dark / White / Gray / Silver / Golden / Red / Army),
	// persisted via CoreData-BackgroundEnt.
	@ObservedObject private var backgroundState = BackgroundColorState.shared

	// App background image, persisted via BackgroundImageEnt.
	@ObservedObject private var backgroundImageState = BackgroundImageState.shared

	var appHasWallpaper: Bool {
		backgroundImageState.imageName != nil
	}
	
	private var TextColor: Color {
		switch backgroundState.background{
		case .dark:
			return AppColors.BLOCK_TEXT_LIGHT
		case .gray:
			return AppColors.BLOCK_TEXT_LIGHTER
		default:
			return AppColors.BLOCK_TEXT_DARK
		}
	}

	var body: some View {
		HStack(alignment: .center) {
			Rectangle()
				.frame(height: 1)
				.frame(minWidth: 5)
				.foregroundColor(TextColor)
			
			CText(
				text: text,
				size: isTablet ? 14 : 10,
				color: appHasWallpaper ? AppColors.WHITE : TextColor,
				weight: .bold
			)
			.padding(.horizontal, 2)
			.background(
				Rectangle()
					.fill(
						appHasWallpaper ? AppColors.DARKEST : Color.clear
					)
			)
			
			Rectangle()
				.frame(height: 1)
				.frame(minWidth: 5)
				.foregroundColor(TextColor)
		}
		.frame(maxWidth: .infinity)
		.onAppear {
			print(backgroundState)
		}
	}
}
