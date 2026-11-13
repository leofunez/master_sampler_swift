//
//  SettingsBackgroundImage.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 16/10/26.
//

import SwiftUI
import CoreData

struct SettingsBackgroundImageView: View {

	// MARK: CORE DATA - BackgroundImageEnt via BackgroundImageState (single source of truth)
	@Environment(\.managedObjectContext) private var viewContext
	@ObservedObject private var imageState = BackgroundImageState.shared
	// .CORE DATA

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
				text: "Covers",
				size: 11,
				color: AppColors.WHITE
			)

			// 4 rows x 4 columns per screen, scroll horizontally
			let itemsPerRow = (BackgroundImageState.allImages.count + 3) / 4

			VStack(spacing: 10) {
				ForEach(0..<4, id: \.self) { rowIdx in
					let start = rowIdx * itemsPerRow
					let end = min(start + itemsPerRow, BackgroundImageState.allImages.count)
					if start < end {
						ScrollView(.horizontal, showsIndicators: false) {
							HStack(spacing: 10) {
								ForEach(start..<end, id: \.self) { idx in
									let name = BackgroundImageState.allImages[idx]
									let isSelected = imageState.imageName == name

									ZStack {
										// Image
										Color.clear
											.aspectRatio(1, contentMode: .fit)
											.overlay(
												Image("\(name)_thumb")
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
