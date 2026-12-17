//
//  SettingsVolumeView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI
import CoreData

struct VolumeSlider: View {
	@State private var initValue: Float = VolumeState.defaultDbValue
	
	// Control left-right limits
	@State private var lastProcessedStep: Int = Int(VolumeState.defaultDbValue)
	
	// MARK: CORE DATA - VolumeEnt via VolumeState (single source of truth)
	@Environment(\.managedObjectContext) private var viewContext
	@ObservedObject private var volumeState = VolumeState.shared
	// .CORE DATA
	
	var body: some View {
		GeometryReader { geometry in
			let totalWidth = geometry.size.width - 24 // Account for thumb padding
			let percentage = (initValue - 1) / (11 - 1) // 0...10 step mapping
			
			ZStack(alignment: .leading) {
				Slider(value: $initValue, in: 1...11, step: 1.0)
					.tint(.clear)
					.opacity(0.03)
					.onChange(of: initValue) { newValue in
						let intValue = Int(newValue)
						
						if (intValue != lastProcessedStep) {
							lastProcessedStep = intValue
							
							if (intValue >= 0 || intValue <= 10) {
								volumeState.setDb(
									Float(intValue),
									context: viewContext
								)
							}
						}
					}
					.onAppear {
						// Restore persisted value, then sync slider UI.
						volumeState.loadFromStore(context: viewContext)
						self.initValue = volumeState.dbValue
						self.lastProcessedStep = Int(volumeState.dbValue)
					}
					// Keep the thumb in sync when the volume changes from
					// elsewhere (e.g. the learned MIDI cycle binding).
					// lastProcessedStep is updated first so the resulting
					// initValue change is treated as already-persisted.
					.onChange(of: volumeState.dbValue) { newValue in
						initValue = newValue
						lastProcessedStep = Int(newValue)
					}
				
				// Progress Track
				Group {
					// Background
					Capsule()
						.fill(AppColors.DARK)
						.frame(height: 3)
					
					// Active Progress Bar
					Capsule()
						.fill(AppColors.WHITE_LIGHT)
						.frame(
							width: max(0, totalWidth * CGFloat(percentage)) + 12,
							height: 3
						)
				}
				.allowsHitTesting(false)
				
				// Handle Control
				Circle()
					.fill(AppColors.WHITE_LIGHT)
					.overlay(
						Circle()
							.stroke(AppColors.DARKEST, lineWidth: 4)
					)
					.frame(width: 20, height: 20)
					.shadow(radius: 2)
					.offset(x: totalWidth * CGFloat(percentage))
					.allowsHitTesting(false)
			}
			.frame(maxHeight: .infinity)
		}
		.frame(height: 24)
	}
}

struct SettingsVolumeView: View {
	@State private var sliderValue: Double = 2.0

	@ObservedObject private var volumeState = VolumeState.shared

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	var body: some View {
		VStack(alignment: .leading) {
			HStack {
				Image(systemName: "dial.medium.fill")
					.foregroundColor(.white)
					.font(
						.system(
							size: isiPad ? 15 : 14,
							weight: .medium
						)
					)
				
				CText(
					text: "Master Volume",
					size: isiPad ? 12 : 11,
					color: AppColors.WHITE
				)

				Spacer()

				CText(
					text: "\(Int((volumeState.dbValue - 1) / 10 * 100))%",
					size: isiPad ? 12 : 10,
					color: AppColors.WHITE,
					weight: .medium
				)
			}

			VolumeSlider()
		}
	}
}
