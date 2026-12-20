//
//  SettingsPatterns.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 17/12/26.
//

import SwiftUI
import CoreData

struct SettingsPatterns: View {
	// CORE DATA - BackgroundPatternEnt via BackgroundPatternState (single source of truth)
	@Environment(\.managedObjectContext) private var viewContext
	@ObservedObject private var patternState = BackgroundPatternState.shared
	// .CORE DATA

	private let columns = Array(
		repeating: GridItem(.flexible(), spacing: 12),
		count: 6
	)

	private func handleSelectedPattern(_ name: String) {
		if patternState.patternName == name {
			patternState.clear(context: viewContext)
		} else {
			patternState.setPattern(name, context: viewContext)
		}
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 10) {
			CText(
				text: "Pattern covers",
				size: 11,
				color: AppColors.WHITE
			)

			LazyVGrid(columns: columns, spacing: 10) {
				ForEach(BackgroundPatternState.allPatterns, id: \.self) { name in
					let isSelected = patternState.patternName == name

					ZStack {
						// Image
						Color.clear
							.aspectRatio(1, contentMode: .fit)
							.overlay(
								Image(name)
									.resizable()
									.scaledToFill()
							)
							.background(AppColors.BG_GRAY)
							.clipShape(RoundedRectangle(cornerRadius: 12))

						// Inner border
						RoundedRectangle(cornerRadius: 10)
							.stroke(AppColors.DARKEST, lineWidth: 2)
							.padding(1)

						// Selected border
						RoundedRectangle(cornerRadius: 12)
							.stroke(
								isSelected ? AppColors.WHITE_LIGHT : AppColors.GRAY.opacity(0.6),
								lineWidth: isSelected ? 3 : 2
							)
					}
					.contentShape(Rectangle())
					.onTapGesture {
						handleSelectedPattern(name)
					}
				}
			}
		}
		.onAppear {
			// Restore persisted value so the selection ring reflects the stored pattern.
			patternState.loadFromStore(context: viewContext)
		}
	}
}
