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

		HStack(spacing: 30) {
			Checkbox(
				text: "White",
				isActive: backgroundState.background == .white
			)
			.onTapGesture {
				handleSelectedBackground(newColor: .white)
			}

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
		}
	}
	.onAppear {
		// Restore persisted value so the checkmarks reflect the stored background.
		backgroundState.loadFromStore(context: viewContext)
	}
}
}
