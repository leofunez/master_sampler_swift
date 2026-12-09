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
	
	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	var isiPhoneX: Bool {
		DeviceState.shared.isiPhoneX
	}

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
										size: isiPad ? 18 : 16,
										weight: .medium
									)
								)
							
							CText(
								text: "Settings",
								size: isiPad ? 16 : 14,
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
										size: isiPad ? 17 : 15,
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
					//SettingsPadColorStyleView()
					//Divider()
					SettingsPadThemeView()
					Divider()
					SettingsMIDIView()
					Divider()
					SettingsBackgroundView()
					SettingsBackgroundImageView()
					Divider()
					SettingsDonateView()
					Divider()
					// .Body
				}
			}
			.navigationBarTitleDisplayMode(.inline)
		}
		.presentationDetents([.large])
		.modifier(PresentationContentModifier())
		.padding(.horizontal, isiPhoneX ? 10 : 20)
	}
}

// MARK: - iOS 16.4+ presentation modifiers
//
// presentationContentInteraction and presentationBackground are only
// available in iOS 16.4+. This modifier applies them conditionally so the
// app can keep iOS 16.0 as its deployment target.
private struct PresentationContentModifier: ViewModifier {
	func body(content: Content) -> some View {
		Group {
			if #available(iOS 16.4, *) {
				content
					.presentationContentInteraction(.scrolls)
					.presentationBackground(AppColors.DARKEST)
			} else {
				content
			}
		}
	}
}
