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

	@State private var selectedSettingsTab: SettingsTab = .themeWallpaper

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
										size: 14,
										weight: .medium
									)
								)

							CText(
								text: "Settings",
								size: 13,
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
										size: 15,
										weight: .medium
									)
								)
						})
						.padding(10)
						// .Close
					}
					.padding(.vertical, 20)
					// .Header

					// Tab Buttons
					HStack(spacing: 0) {
						// MIDI tab hidden until a later release — its case and
						// SettingsMIDIView wiring stay intact below.
						let visibleTabs = SettingsTab.allCases.filter { $0 != .midi }

						ForEach(Array(visibleTabs.enumerated()), id: \.element) { index, tab in
							let lastIndex = index == visibleTabs.count - 1

							Button(action: {
								selectedSettingsTab = tab
							}) {
								CText(
									text: tab.title,
									size: isiPad ? 13 : 11,
									color: selectedSettingsTab == tab ? AppColors.DARKEST : AppColors.GRAY_LIGHTER,
									weight: .bold
								)
								.padding(.vertical, 10)
								.frame(maxWidth: .infinity)
								.background(
									selectedSettingsTab == tab ? AppColors.WHITE_LIGHT : Color.clear
								)
								.cornerRadius(
									index == 0 || lastIndex
									? 4
									: 0
								)
								.overlay(
									Rectangle()
										.frame(width: lastIndex ? 0 : 2)
										.foregroundColor(AppColors.DARK),
									alignment: .trailing
								)
								.contentShape(Rectangle())
							}
							.buttonStyle(.plain)
						}
					}
					.overlay(
						RoundedRectangle(cornerRadius: 6)
							.stroke(AppColors.DARK, lineWidth: 2)
					)
					.padding(.bottom, 30)
					// .Tab Buttons

					// Tab Content
					Group {
						switch selectedSettingsTab {
						case .themeWallpaper:
							SettingsPadThemeView()

							Divider(paddingTop: 15, paddingBottom: 15)

							SettingsBackgroundView()
							SettingsBackgroundImageView()
						case .volumeRepeat:
							SettingsVolumeView()
							Divider()
							SettingsRepeatLevelView()
						case .midi:
							SettingsMIDIView()
						case .info:
							SettingsInfoView()
						}
					}
					.padding(.bottom, 20)
					// .Tab Content
				}
			}
			.navigationBarTitleDisplayMode(.inline)
		}
		.presentationDetents([.large])
		.modifier(PresentationContentModifier())
		.padding(.horizontal, isiPhoneX ? 10 : 20)
	}
}

// MARK: - Settings Tab Enum

enum SettingsTab: String, CaseIterable, Identifiable {
	case themeWallpaper
	case volumeRepeat
	case midi
	case info

	var id: String { rawValue }

	var title: String {
		switch self {
		case .themeWallpaper:
			return "THEMING"
		case .volumeRepeat:
			return "AUDIO"
		case .midi:
			return "MIDI"
		case .info:
			return "INFO"
		}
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
