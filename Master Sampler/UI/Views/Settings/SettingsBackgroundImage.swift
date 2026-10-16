//
//  SettingsBackgroundImage.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 16/10/26.
//

import SwiftUI
import CoreData

struct SettingsBackgroundImageView: View {
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	// MARK: CORE DATA - BackgroundImageEnt via BackgroundImageState (single source of truth)
	@Environment(\.managedObjectContext) private var viewContext
	@ObservedObject private var imageState = BackgroundImageState.shared
	// .CORE DATA

	private let columns = Array(
		repeating: GridItem(.flexible(), spacing: 12),
		count: 4
	)

	private func handleSelectedImage(_ name: String) {
		if imageState.imageName == name {
			imageState.clear(context: viewContext)
		} else {
			imageState.setImage(name, context: viewContext)
		}
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 10) {
			CText(
				text: "Wallpapers",
				size: isTablet ? 14 : 12,
				color: AppColors.WHITE
			)

			LazyVGrid(columns: columns, spacing: 10) {
				ForEach(BackgroundImageState.allImages, id: \.self) { name in
					let isSelected = imageState.imageName == name

					ZStack {
						// Image
						Color.clear
							.aspectRatio(1, contentMode: .fit)
							.overlay(
								Image(name)
									.resizable()
									.scaledToFill()
							)
							.clipped()
							.cornerRadius(12)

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
						handleSelectedImage(name)
					}
				}
			}
		}
		.onAppear {
			// Restore persisted value so the selection ring reflects the stored image.
			imageState.loadFromStore(context: viewContext)
		}
	}
}
