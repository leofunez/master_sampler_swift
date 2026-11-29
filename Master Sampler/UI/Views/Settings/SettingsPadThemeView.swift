//
//  SettingsPadThemeView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI
import CoreData

struct SettingsPadThemeView: View {
	
	@State private var isPressed: Bool = false
	
	// MARK: CORE DATA - PadThemeEnt via PadThemeState
	@Environment(\.managedObjectContext) private var viewContext
	@ObservedObject private var padThemeState = PadThemeState.shared
	// .CORE DATA

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	private var padSize: CGFloat {
		return isiPad ? 150 : 110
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
							size: isiPad ? 16 : 15,
							weight: .medium
						)
					)
				
				CText(
					text: "Pad Theme",
					size: isiPad ? 13 : 12,
					color: AppColors.WHITE,
				)
			}
			
			HStack (spacing: 10) {
				// Solid
				VStack {
					PadFlat(
						padSize: padSize,
						padText: "Snare [1]",
						padIndex: "01",
						padDevice: .dv14,
						showDeviceName: true,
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
					PadFlatStroke(
						padSize: padSize,
						padText: "Snare [1]",
						padIndex: "02",
						padDevice: .dv14,
						showDeviceName: true,
						isPressed: false,
						colorText: AppColors.WHITE,
						colorRegular: AppColors.GREEN,
						colorLight: AppColors.GREEN_LIGHT,
						colorBorder: AppColors.GREEN_BORDER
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
					PadFlatStencil(
						padSize: padSize,
						padText: "Snare [1]",
						padIndex: "03",
						padDevice: .dv14,
						padColor: AppColors.GREEN,
						showDeviceName: true,
						colorRegular: AppColors.GREEN,
						colorLight: AppColors.GREEN_LIGHT,
						colorBorder: AppColors.GREEN_BORDER,
						isPressed: false,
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
