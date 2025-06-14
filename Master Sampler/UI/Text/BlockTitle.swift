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

	var body: some View {
		HStack(alignment: .center) {
			Rectangle()
				.frame(height: 1)
				.frame(minWidth: 5)
				.foregroundColor(
					AppColors.DARK_TEXT
				)
			
			CText(
				text: text,
				size: isTablet ? 12 : 10,
				color: AppColors.DARK_TEXT,
				weight: .bold
			)
			.padding(.horizontal, 2)
			
			Rectangle()
				.frame(height: 1)
				.frame(minWidth: 5)
				.foregroundColor(
					AppColors.DARK_TEXT
				)
		}
		.frame(maxWidth: .infinity)
	}
}
