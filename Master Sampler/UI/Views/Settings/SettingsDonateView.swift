//
//  SettingsDonateView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI


struct SettingsDonateView: View {
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	var body: some View {
		VStack(alignment: .leading, spacing: 10) {
			HStack (alignment: .center) {
				Image(systemName: "dollarsign.circle")
					.foregroundColor(.white)
					.font(
						.system(
							size: isTablet ? 19 : 17,
							weight: .medium
						)
					)
				
				CText(
					text: "Donate",
					size: isTablet ? 14 : 12,
					color: AppColors.WHITE,
				)
			}
		}
	}
}
