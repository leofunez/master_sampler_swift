//
//  BlockTitle.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 11/04/25.
//

import SwiftUI

struct BlockTitle: View {
	var text: String = ""

	// App background image, persisted via BackgroundImageEnt.
	@ObservedObject private var backgroundImageState = BackgroundImageState.shared
	// App background pattern, persisted via BackgroundPatternEnt.
	@ObservedObject private var patternState = BackgroundPatternState.shared

	var appHasWallpaper: Bool {
		backgroundImageState.imageName != nil
	}

	var appHasPattern: Bool {
		patternState.patternName != nil
	}

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	var body: some View {
		HStack(alignment: .center) {
			Rectangle()
				.frame(height: 1)
				.frame(minWidth: 5)
				.foregroundColor(AppColors.BLOCK_TEXT_DARK)
			
			CText(
				text: text,
				size: isiPad ? 11 : 10,
				color: (appHasWallpaper || appHasPattern) ? AppColors.WHITE : AppColors.BLOCK_TEXT_DARK,
				weight: .bold
			)
			.padding(.horizontal, 2)
			.background(
				Rectangle()
					.fill(
						(appHasWallpaper || appHasPattern) ? AppColors.DARKEST : Color.clear
					)
			)
			
			Rectangle()
				.frame(height: 1)
				.frame(minWidth: 5)
				.foregroundColor(AppColors.BLOCK_TEXT_DARK)
		}
		.frame(maxWidth: .infinity)
	}
}
