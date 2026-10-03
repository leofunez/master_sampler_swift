//
//  SettingBackground.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI
import CoreData

struct SettingsBackgroundView: View {
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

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
		
		VStack(alignment: .leading, spacing: 20) {
			HStack(spacing: 30) {
				Checkbox(
					text: "Dark",
					isActive: backgroundState.background == .dark
				)
				.onTapGesture {
					handleSelectedBackground(newColor: .dark)
				}
				
				Checkbox(
					text: "Gray",
					isActive: backgroundState.background == .gray
				)
				.onTapGesture {
					handleSelectedBackground(newColor: .gray)
				}
				
				Checkbox(
					text: "White",
					isActive: backgroundState.background == .white
				)
				.onTapGesture {
					handleSelectedBackground(newColor: .white)
				}

				Checkbox(
					text: "Red",
					isActive: backgroundState.background == .red
				)
				.onTapGesture {
					handleSelectedBackground(newColor: .red)
				}
			}

			HStack(spacing: 30) {
				Checkbox(
					text: "Silver",
					isActive: backgroundState.background == .silver
				)
				.onTapGesture {
					handleSelectedBackground(newColor: .silver)
				}

				Checkbox(
					text: "Golden",
					isActive: backgroundState.background == .golden
				)
				.onTapGesture {
					handleSelectedBackground(newColor: .golden)
				}
				
				Checkbox(
					text: "Army",
					isActive: backgroundState.background == .army
				)
				.onTapGesture {
					handleSelectedBackground(newColor: .army)
				}

				Checkbox(
					text: "Aqua",
					isActive: backgroundState.background == .aqua
				)
				.onTapGesture {
					handleSelectedBackground(newColor: .aqua)
				}
			}
		}
	}
	.onAppear {
		// Restore persisted value so the checkmarks reflect the stored background.
		backgroundState.loadFromStore(context: viewContext)
	}
}
}
