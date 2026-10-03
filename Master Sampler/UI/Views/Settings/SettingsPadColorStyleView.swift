//
//  SettingsPadColorStyleView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI
import CoreData

struct SettingsPadColorStyleView: View {
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	// MARK: CORE DATA - PadColorStyleEnt via PadColorStyleState
	@Environment(\.managedObjectContext) private var viewContext
	@ObservedObject private var colorStyleState = PadColorStyleState.shared
	// .CORE DATA
	
	private func handleSelectedPadColor(newColor: PadColorStyleEnum) {
		guard newColor != colorStyleState.colorStyle else { return }
		colorStyleState.setColorStyle(newColor, context: viewContext)
	}
	
	var body: some View {
		VStack(alignment: .leading, spacing: 20) {
			HStack (alignment: .center) {
				Image(systemName: "paintbrush.fill")
					.foregroundColor(.white)
					.font(
						.system(
							size: isTablet ? 17 : 15,
							weight: .medium
						)
					)
				
				CText(
					text: "Pad Color Style",
					size: isTablet ? 14 : 12,
					color: AppColors.WHITE,
				)
			}
			
			HStack(spacing: 20) {
				Checkbox(
					text: "Original",
					isActive: colorStyleState.colorStyle == .original
				)
				.onTapGesture {
					handleSelectedPadColor(newColor: .original)
				}
				
				Checkbox(
					text: "Neon",
					isActive: colorStyleState.colorStyle == .neon
				)
				.onTapGesture {
					handleSelectedPadColor(newColor: .neon)
				}
				
				Checkbox(
					text: "Vivid",
					isActive: colorStyleState.colorStyle == .vivid
				)
				.onTapGesture {
					handleSelectedPadColor(newColor: .vivid)
				}
				
				Checkbox(
					text: "Dark",
					isActive: colorStyleState.colorStyle == .dark
				)
				.onTapGesture {
					handleSelectedPadColor(newColor: .dark)
				}
			}
		}
		.onAppear {
			// Restore persisted value so the checkmarks reflect the stored style.
			colorStyleState.loadFromStore(context: viewContext)
		}
	}
}
