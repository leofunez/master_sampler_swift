//
//  SettingsView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 29/09/26.
//

import SwiftUI
import CoreData

struct VolumeSlider: View {
	@Binding var value: Double
	var height: CGFloat = 1

	@State private var initValue: Float = 5.0

	// Control left-right limits
	@State private var lastProcessedStep: Int = 5

	// MARK: CORE DATA - VolumeEnt
	@Environment(\.managedObjectContext) private var viewContext

	// GET
	@FetchRequest(
		entity: VolumeEnt.entity(),
		sortDescriptors: []
	)
	private var volumeDB: FetchedResults<VolumeEnt>

	// SET
	func saveVolumeToDB(newVolume: Float, context: NSManagedObjectContext) {
		do {
			let volume: VolumeEnt

			if let existing = volumeDB.first {
				volume = existing
			} else {
				volume = VolumeEnt(context: context)
			}

			volume.value = newVolume

			try context.save()

			print("✅ Volume saved/updated to: \(newVolume)")
		} catch {
			print("❌ Failed to save/update volume: \(error.localizedDescription)")
		}
	}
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
								saveVolumeToDB(
									newVolume: Float(intValue),
									context: viewContext
								)
							}
						}
					}
					.onAppear {
						// Set the initial value with the one of DB
						self.initValue = volumeDB.first?.value ?? 5.0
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
	@Binding var value: Double
	var height: CGFloat = 1 // Set your custom height here
	
	var body: some View {
		GeometryReader { geometry in
			let totalWidth = geometry.size.width - 24 // Account for thumb padding
			let percentage = (value - 1) / (3 - 1) // 1...3 step mapping
			
			ZStack(alignment: .leading) {
				// 1. Native Slider (invisible, driving the touch gestures)
				Slider(value: $value, in: 1...3, step: 1.0)
					.tint(.clear) // Hides native bar track
					.opacity(0.03) // Keeps it alive for gestures
				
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
			
			VolumeSlider(
				value: $sliderValue
			)
			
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
	@State private var sliderValue: Double = 2.0
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	var currentLabel: String {
		switch sliderValue {
		case 1: return "Low"
		case 3: return "High"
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
			
			RepeatLevelSlider(
				value: $sliderValue,
				height: 12
			)
			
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
	
	var body: some View {
		VStack(alignment: .leading) {
			HStack (alignment: .center) {
				// camera.metering.center.weighted.average
				// app.shadow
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
			
			HStack {
				VStack {
					Rectangle()
						.fill(AppColors.DARK)
						.cornerRadius(4)
						.aspectRatio(1, contentMode: .fit)
					
					CText(
						text: "Solid",
						size: isTablet ? 12 : 10,
						color: AppColors.WHITE,
						weight: .medium
					)
				}
				
				VStack {
					Rectangle()
						.fill(AppColors.DARK)
						.cornerRadius(4)
						.aspectRatio(1, contentMode: .fit)
					
					CText(
						text: "Bordered",
						size: isTablet ? 12 : 10,
						color: AppColors.WHITE,
						weight: .medium
					)
				}
				
				VStack {
					Rectangle()
						.fill(AppColors.DARK)
						.cornerRadius(4)
						.aspectRatio(1, contentMode: .fit)
					
					CText(
						text: "Outlined",
						size: isTablet ? 12 : 10,
						color: AppColors.WHITE,
						weight: .medium
					)
				}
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
					SettingsPadThemeView()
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
