//
//  SettingsBackgroundImage.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 16/10/26.
//

import SwiftUI
import CoreData
import UIKit

struct SettingsBackgroundImageView: View {

	// MARK: CORE DATA - BackgroundImageEnt via BackgroundImageState (single source of truth)
	@Environment(\.managedObjectContext) private var viewContext
	@ObservedObject private var imageState = BackgroundImageState.shared
	// .CORE DATA

	@State private var thumbnailsPreloaded: Bool = false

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
				text: "Covers",
				size: 11,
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
								Image("\(name)_thumb")
									.resizable()
									.scaledToFill()
							)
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
						handleSelectedImage(name)
					}
					.drawingGroup()
				}
			}
		}
		.onAppear {
			// Restore persisted value so the selection ring reflects the stored image.
			imageState.loadFromStore(context: viewContext)

			// Decode all wallpaper thumbnails on a background queue so they’re
			// cached by UIImage(named:) before the user scrolls to them. This
			// avoids main-thread image decode during scroll and keeps the first
			// Settings open fast without paying the cost at app launch (only
			// paid when the user actually opens Settings).
			guard !thumbnailsPreloaded else { return }
			DispatchQueue.global(qos: .userInitiated).async {
				for i in 1...48 {
					let _ = UIImage(named: "bg_\(i)_thumb")
				}
				DispatchQueue.main.async {
					self.thumbnailsPreloaded = true
				}
			}
		}
	}
}
