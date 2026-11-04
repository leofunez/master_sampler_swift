//
//  SettingsPadThemeView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI
import CoreData

struct SettingsPadThemeView: View {
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	@State private var isPressed: Bool = false
	
	// MARK: CORE DATA - PadThemeEnt via PadThemeState
	@Environment(\.managedObjectContext) private var viewContext
	@ObservedObject private var padThemeState = PadThemeState.shared
	// .CORE DATA
	
	private var padSize: CGFloat {
		return isTablet ? 150 : 110
	}
	
	private func handleSelectedPad(_ newPad: PadThemeEnum) {
		guard newPad != padThemeState.theme else { return }
		
		padThemeState.setTheme(
			newPad,
			context: viewContext
		)
	}
	
	var body: some View {
		VStack(alignment: .leading, spacing: 20) {
			HStack (alignment: .center) {
				Image(systemName: "camera.metering.center.weighted.average")
					.foregroundColor(.white)
					.font(
						.system(
							size: isTablet ? 17 : 15,
							weight: .medium
						)
					)
				
				CText(
					text: "Pad Theme",
					size: isTablet ? 14 : 12,
					color: AppColors.WHITE,
				)
			}
			
			HStack (spacing: 10) {
				// Solid
				VStack {
					PadSolid(
						padSize: padSize,
						padText: "Snare [1]",
						padIndex: "01",
						padDevice: .dv14,
						showDeviceName: true,
						colorText: AppColors.DARK,
						colorRegular: AppColors.GREEN,
						colorLight: AppColors.GREEN_LIGHT,
						colorBorder: AppColors.GREEN_BORDER,
						isPressed: false
					)
					
					Checkbox(
						text: "Solid",
						isActive: padThemeState.theme == .solid
					)
				}
				.onTapGesture {
					handleSelectedPad(.solid)
				}
				// .Solid
				
				// Stroke
				VStack {
					PadStroke(
						padSize: padSize,
						padText: "Snare [1]",
						padIndex: "02",
						padDevice: .dv14,
						showDeviceName: true,
						colorRegular: AppColors.GREEN,
						colorLight: AppColors.GREEN_LIGHT,
						colorBorder: AppColors.GREEN_BORDER,
						isPressed: false,
						isStroke: true
					)
					
					Checkbox(
						text: "Stroke",
						isActive: padThemeState.theme == .stroke
					)
				}
				.onTapGesture {
					handleSelectedPad(.stroke)
				}
				// .Stroke
				
				// Stencil
				VStack {
					PadStroke(
						padSize: padSize,
						padText: "Snare [1]",
						padIndex: "03",
						padDevice: .dv14,
						showDeviceName: true,
						colorRegular: AppColors.GREEN,
						colorLight: AppColors.GREEN_LIGHT,
						colorBorder: AppColors.GREEN_BORDER,
						isPressed: false
					)
					
					Checkbox(
						text: "Stencil",
						isActive: padThemeState.theme == .stencil
					)
				}
				.onTapGesture {
					handleSelectedPad(.stencil)
				}
				// .Stencil
			}
		}
		.onAppear {
			// Restore persisted value so the checkmarks reflect the stored theme.
			padThemeState.loadFromStore(context: viewContext)
		}
	}
}
