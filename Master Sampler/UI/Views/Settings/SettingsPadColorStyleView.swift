//
//  SettingsPadColorStyleView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI
import CoreData

struct SettingsPadColorStyleView: View {
	
	// MARK: CORE DATA - PadColorStyleEnt via PadColorStyleState
	@Environment(\.managedObjectContext) private var viewContext
	@ObservedObject private var colorStyleState = PadColorStyleState.shared
	@ObservedObject private var backgroundState = BackgroundColorState.shared
	// .CORE DATA

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	private func handleSelectedPadColor(newColor: PadColorStyleEnum) {
		guard newColor != colorStyleState.colorStyle else { return }
		colorStyleState.setColorStyle(newColor, context: viewContext)
	}
	
	private func setDefaultPadColor(bgColorSelected: BackgroundColorEnum) {
		/*
		switch bgColorSelected {
		case .dark, .gray:
			handleSelectedPadColor(newColor: .original)
		default:
			handleSelectedPadColor(newColor: .dark)
		}
		*/
		handleSelectedPadColor(newColor: .original)
	}
	
	var body: some View {
		VStack(alignment: .leading, spacing: 20) {
			HStack (alignment: .center) {
				Image(systemName: "paintbrush.fill")
					.foregroundColor(.white)
					.font(
						.system(
							size: isiPad ? 17 : 15,
							weight: .medium
						)
					)
				
				CText(
					text: "Pad Colored Style",
					size: isiPad ? 14 : 12,
					color: AppColors.WHITE,
				)
			}
			
			HStack(spacing: 20) {
				Checkbox(
					text: "Dark",
					isActive: colorStyleState.colorStyle == .dark
				)
				.onTapGesture {
					handleSelectedPadColor(newColor: .dark)
				}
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
			}
		}
		.onChange(of: backgroundState.background) { _ in
			setDefaultPadColor(bgColorSelected: backgroundState.background)
		}
		.onAppear {
			// Restore persisted value so the checkmarks reflect the stored style.
			colorStyleState.loadFromStore(context: viewContext)
		}
	}
}
