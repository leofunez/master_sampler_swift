//
//  SettingBackground.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI
import CoreData

enum BackgroundTabsEnum: String, CaseIterable, Identifiable {
	case darkPad  = "For Dark Pads"
	case colorPad = "For Color Pads"
	
	var id: String { self.rawValue }
}

struct SettingsBackgroundView: View {
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	@State private var selectedTab: BackgroundTabsEnum = .darkPad

	// MARK: CORE DATA - BackgroundEnt via BackgroundColorState (single source of truth)
	@Environment(\.managedObjectContext) private var viewContext
	@ObservedObject private var backgroundState = BackgroundColorState.shared
	// .CORE DATA
	
	private func handleSelectedBackground(newColor: BackgroundColorEnum) {
		guard newColor != backgroundState.background else { return }
		backgroundState.setBackground(newColor, context: viewContext)
	}
	
	var body: some View {
		VStack(alignment: .leading, spacing: 10) {
			HStack (alignment: .center) {
				Image(systemName: "paint.bucket.classic")
					.foregroundColor(.white)
					.font(
						.system(
							size: isTablet ? 17 : 15,
							weight: .medium
						)
					)
				
				CText(
					text: "Background Color",
					size: isTablet ? 14 : 12,
					color: AppColors.WHITE,
				)
			}
			
			// Tabs
			Picker("Background", selection: $selectedTab) {
				ForEach(BackgroundTabsEnum.allCases) { tab in
					CText(text: tab.rawValue, size: 12).tag(tab)
				}
			}
			.pickerStyle(.segmented)
			.padding(.bottom, 10)
			.cornerRadius(4).onAppear {
				let customFont = UIFont(name: "KodeMono-Bold", size: 12) ?? UIFont.systemFont(ofSize: 12)
				
				// Inactive
				UISegmentedControl.appearance().setTitleTextAttributes([
					.font: customFont,
					.foregroundColor: UIColor.gray
				], for: .normal)
				
				// Active
				UISegmentedControl.appearance().setTitleTextAttributes([
					.font: customFont,
					.foregroundColor: UIColor.white
				], for: .selected)
			}
			// .Tabs
			
			VStack(alignment: .leading, spacing: 10) {
				if (selectedTab == .darkPad) {
					CText(text: "Solid Colors", size: 10)

					HStack(spacing: 10) {
						ColorPicker(
							color: AppColors.WHITE,
							isSelected: backgroundState.background == .white
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .white)
						}
						
						ColorPicker(
							color: AppColors.BG_SILVER,
							isSelected: backgroundState.background == .silver
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .silver)
						}
						
						ColorPicker(
							color: AppColors.BG_ARMI,
							isSelected: backgroundState.background == .army
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .army)
						}
						
						ColorPicker(
							color: AppColors.BG_AQUA,
							isSelected: backgroundState.background == .aqua
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .aqua)
						}
						
						ColorPicker(
							color: AppColors.BG_GOLDEN,
							isSelected: backgroundState.background == .golden
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .golden)
						}
						
						ColorPicker(
							color: AppColors.BG_RED,
							isSelected: backgroundState.background == .red
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .red)
						}
					}
					
					CText(text: "Neon Gradients", size: 10)

					HStack(spacing: 10) {
						ColorPicker(
							color: AppColors.BG_NEON_1,
							isSelected: backgroundState.background == .neon1
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .neon1)
						}

						ColorPicker(
							color: AppColors.BG_NEON_2,
							isSelected: backgroundState.background == .neon2
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .neon2)
						}

						ColorPicker(
							color: AppColors.BG_NEON_3,
							isSelected: backgroundState.background == .neon3
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .neon3)
						}

						ColorPicker(
							color: AppColors.BG_NEON_4,
							isSelected: backgroundState.background == .neon4
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .neon4)
						}

						ColorPicker(
							color: AppColors.BG_NEON_5,
							isSelected: backgroundState.background == .neon5
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .neon5)
						}

						ColorPicker(
							color: AppColors.BLUE_NEON,
							isSelected: backgroundState.background == .neon6
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .neon6)
						}
					}
				} else {
					CText(text: "Solid Colors", size: 10)

					HStack(spacing: 10) {
						ColorPicker(
							color: AppColors.BG_DARK,
							isSelected: backgroundState.background == .dark
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .dark)
						}

						ColorPicker(
							color: AppColors.BG_GRAY,
							isSelected: backgroundState.background == .gray
						)
						.onTapGesture {
							handleSelectedBackground(newColor: .gray)
						}
					}
				}
			}
		}
		.onAppear {
			// Restore persisted value so the checkmarks reflect the stored background.
			backgroundState.loadFromStore(context: viewContext)

			// Set selectedTab by default based on the backgroundState
			if (backgroundState.background == .dark || backgroundState.background == .gray) {
				self.selectedTab = .colorPad
			} else {
				self.selectedTab = .darkPad
			}
		}
	}
}
