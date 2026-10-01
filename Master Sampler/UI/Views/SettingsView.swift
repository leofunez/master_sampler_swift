//
//  SettingsView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 29/09/26.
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
				
				// Progress Track
				Group {
					// Background
					Capsule()
						.fill(AppColors.DARK)
						.frame(height: 3)
					
					// Active Progress Bar
					Capsule()
						.fill(AppColors.GREEN)
						.frame(
							width: max(0, totalWidth * CGFloat(percentage)) + 12,
							height: 3
						)
				}
				.allowsHitTesting(false)
				
				// Handle Control
				Circle()
					.fill(Color.white)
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
				// 1. Native Slider (invisible, driving the touch gestures)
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
				
				// 2. Your Custom Height Progress Track
				Group {
					// Background
					Capsule()
						.fill(AppColors.DARK)
						.frame(height: 3)
					
					// Active Progress Bar
					Capsule()
						.fill(AppColors.GREEN)
						.frame(
							width: max(0, totalWidth * CGFloat(percentage)) + 12,
							height: 3
						)
				}
				.allowsHitTesting(false) // Passes all touches down to the slider layer
				
				// 3. Custom Uniform Handle (Thumb)
				Circle()
					.fill(Color.white)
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

struct SettingsVolumeView: View {
	@State private var sliderValue: Double = 2.0
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	var body: some View {
		VStack(alignment: .leading) {
			HStack {
				Image(systemName: "dial.medium.fill")
					.foregroundColor(.white)
					.font(
						.system(
							size: isTablet ? 16 : 14,
							weight: .medium
						)
					)
				
				CText(
					text: "Master Volume",
					size: isTablet ? 14 : 12,
					color: AppColors.WHITE
				)
			}
			
			VolumeSlider()
			
			HStack {
				CText(
					text: "0%",
					size: isTablet ? 12 : 10,
					color: AppColors.WHITE,
					weight: .medium
				)
				Spacer()
				CText(
					text: "50%",
					size: isTablet ? 12 : 10,
					color: AppColors.WHITE,
					weight: .medium
				)
				Spacer()
				CText(
					text: "100%",
					size: isTablet ? 12 : 10,
					color: AppColors.WHITE,
					weight: .medium
				)
			}
			.padding(.top, 5)
		}
	}
}

struct SettingsRepeatLevelView: View {
	@ObservedObject private var repeatState = RepeatState.shared

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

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
							size: isTablet ? 16 : 14,
							weight: .medium
						)
					)
				
				CText(
					text: "Repeat Level",
					size: isTablet ? 14 : 12,
					color: AppColors.WHITE
				)
			}
			
			RepeatLevelSlider()
			
			HStack {
				CText(
					text: "Low",
					size: isTablet ? 12 : 10,
					color: AppColors.WHITE,
					weight: .medium
				)
				Spacer()
				CText(
					text: "Mid",
					size: isTablet ? 12 : 10,
					color: AppColors.WHITE,
					weight: .medium
				)
				Spacer()
				CText(
					text: "High",
					size: isTablet ? 12 : 10,
					color: AppColors.WHITE,
					weight: .medium
				)
			}
			.foregroundColor(.gray)
			.padding(.horizontal, 5)
			.padding(.top, 5)
		}
	}
}

struct SettingsPadThemeView: View {
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	@State private var isPressed: Bool = false

	// MARK: CORE DATA - PadThemeEnt via PadThemeState
	@Environment(\.managedObjectContext) private var viewContext
	@ObservedObject private var padThemeState = PadThemeState.shared
	// .CORE DATA

	private var padSize: CGFloat = 110

	private func handleSelectedPad(_ newPad: PadThemeEnum) {
		guard newPad != padThemeState.theme else { return }

		padThemeState.setTheme(
			newPad,
			context: viewContext
		)
	}

	var body: some View {
		VStack(alignment: .leading) {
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
						padDevice: .dv14,
						showDeviceName: true,
						colorText: AppColors.DARK,
						colorRegular: AppColors.GREEN,
						colorLight: AppColors.GREEN_LIGHT,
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
						padDevice: .dv14,
						showDeviceName: true,
						colorRegular: AppColors.GREEN,
						colorLight: AppColors.GREEN_LIGHT,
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
						padDevice: .dv14,
						showDeviceName: true,
						colorRegular: AppColors.GREEN,
						colorLight: AppColors.GREEN_LIGHT,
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

struct SettingsPadColorStyleView: View {
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	// MARK: CORE DATA - PadColorStyleEnt via PadColorStyleState (single source of truth)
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
							size: isTablet ? 19 : 17,
							weight: .medium
						)
					)
				
				CText(
					text: "Pad Color Style",
					size: isTablet ? 14 : 12,
					color: AppColors.WHITE,
				)
			}
			
			HStack(spacing: 30) {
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
					text: "Pastel",
					isActive: colorStyleState.colorStyle == .pastel
				)
				.onTapGesture {
					handleSelectedPadColor(newColor: .pastel)
				}
			}
		}
		.onAppear {
			// Restore persisted value so the checkmarks reflect the stored style.
			colorStyleState.loadFromStore(context: viewContext)
		}
	}
}

struct SettingsDonateView: View {
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	var body: some View {
		VStack(alignment: .leading, spacing: 10) {
			HStack (alignment: .center) {
				Image(systemName: "dollarsign.circle")
					.foregroundColor(.white)
					.font(
						.system(
							size: isTablet ? 19 : 17,
							weight: .medium
						)
					)
				
				CText(
					text: "Donate",
					size: isTablet ? 14 : 12,
					color: AppColors.WHITE,
				)
			}
		}
	}
}

struct ModalSettingsView: View {
	@Binding var isPresented: Bool
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	var body: some View {
		NavigationStack {
			ScrollView {
				VStack(alignment: .leading, spacing: 0) {
					// Header
					HStack {
						HStack {
							Image(systemName: "slider.vertical.3")
								.foregroundColor(.white)
								.font(
									.system(
										size: isTablet ? 18 : 16,
										weight: .medium
									)
								)
							
							CText(
								text: "Settings",
								size: isTablet ? 16 : 14,
								color: AppColors.WHITE
							)
						}
						
						Spacer()
						
						// Close
						Button(action: {
							isPresented.toggle()
						}, label: {
							Image(systemName: "xmark")
								.foregroundColor(.white)
								.font(
									.system(
										size: isTablet ? 17 : 15,
										weight: .medium
									)
								)
						})
						.padding(10)
						// .Close
					}
					.padding(.top, 20)
					
					Divider(height: 2, paddingTop: 20)
					// .Header
					
					// Body
					SettingsVolumeView()
					Divider()
					SettingsRepeatLevelView()
					Divider()
					SettingsPadColorStyleView()
					Divider()
					SettingsPadThemeView()
					Divider()
					SettingsDonateView()
					Divider()
					// .Body
				}
			}
			.navigationBarTitleDisplayMode(.inline)
		}
		.presentationDetents([.large])
		.presentationContentInteraction(.scrolls)
		.presentationBackground(AppColors.DARKEST)
		.padding(.horizontal, 20)
	}
}
