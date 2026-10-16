//
//  SettingsView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 29/09/26.
//

import SwiftUI
import CoreData

struct ModalSettingsView: View {
	@Binding var isPresented: Bool
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	var body: some View {
		NavigationStack {
			ScrollView(showsIndicators: false) {
				VStack(alignment: .leading, spacing: 0) {
					// Header
					HStack {
						HStack {
							Image(systemName: "slider.vertical.3")
								.foregroundColor(.white)
								.font(
									.system(
										size: isTablet ? 18 : 16,
										weight: .medium
									)
								)
							
							CText(
								text: "Settings",
								size: isTablet ? 16 : 14,
								color: AppColors.WHITE
							)
						}
						
						Spacer()
						
						// Close
						Button(action: {
							isPresented.toggle()
						}, label: {
							Image(systemName: "xmark")
								.foregroundColor(.white)
								.font(
									.system(
										size: isTablet ? 17 : 15,
										weight: .medium
									)
								)
						})
						.padding(10)
						// .Close
					}
					.padding(.top, 20)
					
					Divider(height: 2, paddingTop: 20)
					// .Header
					
					// Body
					SettingsVolumeView()
					Divider()
					SettingsRepeatLevelView()
					Divider()
					SettingsBackgroundView()
					Divider()
					SettingsBackgroundImageView()
					Divider()
					SettingsPadColorStyleView()
					Divider()
					SettingsPadThemeView()
					Divider()
					SettingsDonateView()
					Divider()
					// .Body
				}
			}
			.navigationBarTitleDisplayMode(.inline)
		}
		.presentationDetents([.large])
		.presentationContentInteraction(.scrolls)
		.presentationBackground(AppColors.DARKEST)
		.padding(.horizontal, 20)
	}
}
