//
//  SettingsRepeatLevelView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI
import CoreData

struct RepeatLevelSlider: View {
	@State private var initValue: Float = RepeatState.defaultLevel
	
	// Control left-right limits (dedupe: only persist once per integer step).
	@State private var lastProcessedStep: Int = Int(RepeatState.defaultLevel)
	
	// MARK: CORE DATA - RepeatLevelEnt via RepeatState (single source of truth)
	@Environment(\.managedObjectContext) private var viewContext
	@ObservedObject private var repeatState = RepeatState.shared
	// .CORE DATA
	
	var body: some View {
		GeometryReader { geometry in
			let totalWidth = geometry.size.width - 24 // Account for thumb padding
			let percentage = initValue / 10 // 0...10 level mapping
			
			ZStack(alignment: .leading) {
				// Native Slider
				Slider(value: $initValue, in: 0...10, step: 1.0)
					.tint(.clear) // Hides native bar track
					.opacity(0.03) // Keeps it alive for gestures
					.onChange(of: initValue) { newValue in
						let intValue = Int(newValue)
						
						if intValue != lastProcessedStep {
							lastProcessedStep = intValue
							
							if intValue >= 0 && intValue <= 10 {
								repeatState.setLevel(
									Float(intValue),
									context: viewContext
								)
							}
						}
					}
					.onAppear {
						// Restore persisted value, then sync slider UI.
						repeatState.loadFromStore(context: viewContext)
						
						self.initValue = repeatState.level
						self.lastProcessedStep = Int(repeatState.level)
					}
					// Keep the thumb in sync when the level changes from
					// elsewhere (e.g. the learned MIDI cycle binding).
					// lastProcessedStep is updated first so the resulting
					// initValue change is treated as already-persisted.
					.onChange(of: repeatState.level) { newLevel in
						initValue = newLevel
						lastProcessedStep = Int(newLevel)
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
				.allowsHitTesting(false) // Passes all touches down to the slider layer
				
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
		.frame(height: 25)
	}
}

struct SettingsRepeatLevelView: View {
	@ObservedObject private var repeatState = RepeatState.shared

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	var currentLabel: String {
		switch Int(repeatState.level) {
		case 0...3: return "Low"
		case 7...10: return "High"
		default: return "Mid"
		}
	}
	
	var body: some View {
		VStack(alignment: .leading) {
			HStack {
				Image(systemName: "repeat")
					.foregroundColor(.white)
					.font(
						.system(
							size: isiPad ? 15 : 14,
							weight: .medium
						)
					)
				
				CText(
					text: "Loop Level",
					size: isiPad ? 12 : 11,
					color: AppColors.WHITE
				)

				Spacer()

				CText(
					text: "\(Int(repeatState.level / 10 * 100))%",
					size: isiPad ? 12 : 10,
					color: AppColors.WHITE,
					weight: .medium
				)
			}

			RepeatLevelSlider()
		}
	}
}
