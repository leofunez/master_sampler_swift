//
//  MakerAddView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 4/05/25.
//

import AudioKit
import SwiftUI

struct MakerAddView: View {
	@Binding var isPresented: Bool
	@Binding var selectedSound: SoundModel
	@Binding var selectedPad: Int

	var selectedBank: String = ""

	@StateObject private var loader = SoundsLoader()

	@State var selectedOption: DeviceModel = .dv5
	@State var allSounds: [String: [SoundModel]] = [:]

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	let options: [DeviceModel] = DeviceModel.allCases

	let selectedBankOptions: [String: String] = [
		"Set 1": "A",
		"Set 2": "B",
		"Set 3": "C",
		"Set 4": "D",
		"Set 5": "E",
		"Set 6": "F",
		"Set 7": "G",
		"Set 8": "H",
	]

	let getDeviceColor: [DeviceModel: Color] = [
		.dv14: AppColors.GREEN,
		.dv5: AppColors.ORANGE,
		.dv55: AppColors.WHITE,
		.dvj: AppColors.BLUE,
		.dvcl: AppColors.PURPLE,
		.dv21: AppColors.YELLOW,
		.dvcz: AppColors.RED,
	]

	// Decode all JSON on a background thread so the sheet presents instantly
	// and the main thread is never blocked during sound list loading.
	func loadAllSounds() {
		DispatchQueue.global(qos: .userInitiated).async {
			let sounds = loader.loadAllSounds()
			DispatchQueue.main.async {
				allSounds = sounds
			}
		}
	}

	func addSound(sound: SoundModel) {
		selectedSound = sound
	}

	func playSound(sound: SoundModel) {
		let player = AudioKitPlayerPool.shared.player(
			for: sound.name,
			volume: sound.volume
		)
		player.play()
	}

	var body: some View {
		VStack(spacing: 20) {
			// Header
			HStack {
				HStack(spacing: 5) {
					CText(
						text: "Add New Sound →",
						size: isTablet ? 16 : 14,
						color: .white,
						weight: .bold
					)
					CText(
						text: "[Bank \(selectedBankOptions[selectedBank] ?? "A") - Pad \(selectedPad + 1)]",
						size: isTablet ? 16 : 14,
						color: AppColors.DARK_TEXT,
						weight: .regular
					)
				}

				Spacer()

				Button(action: {
					isPresented.toggle()
				}, label: {
					Image(systemName: "xmark")
						.foregroundColor(.white)
						.font(.system(size: isTablet ? 17 : 15, weight: .medium))
				})
				.padding(10)
			}
			.padding(.horizontal, 20)
			// .Header

			// Body
			VStack(spacing: 30) {
				// Tab Buttons
				ScrollView(.horizontal, showsIndicators: false) {
					HStack(spacing: 0) {
						ForEach(options, id: \.self) { device in
							if device.rawValue != "maker" {
								let deviceName = device.rawValue
								let isTabActive = selectedOption == device
								VStack {
									CText(
										text: "\(deviceName)",
										size: isTablet ? 14 : 12,
										color: isTabActive ? AppColors.WHITE : AppColors.DARK_TEXT,
										weight: .regular
									)
								}
								.padding(.vertical, 14)
								.padding(.horizontal, 20)
								.contentShape(Rectangle())
								.overlay(
									Rectangle()
										.frame(height: isTabActive ? 3 : 0)
										.foregroundStyle(getDeviceColor[selectedOption] ?? AppColors.WHITE),
									alignment: .bottom
								)
								.onTapGesture {
									selectedOption = device
								}
							}
						}
					}
					.overlay(
						Rectangle()
							.frame(height: 1)
							.foregroundStyle(AppColors.DARK_TEXT),
						alignment: .bottom
					)
					.padding(.horizontal, 20)
				}
				// .Tab Buttons

				// Tabs Content
				VStack(alignment: .leading, spacing: 10) {
					let currentSounds = allSounds[selectedOption.rawValue] ?? []

					CText(
						text: "_\(currentSounds.count) sounds",
						size: isTablet ? 12 : 10,
						color: .white,
						weight: .regular
					)

					// Sound List
					ScrollView(showsIndicators: false) {
						VStack(spacing: 8) {
							ForEach(0..<currentSounds.count, id: \.self) { index in
								let rowNumber = index <= 8 ? "0\(index + 1)." : "\(index + 1)."
								let currentSound = currentSounds[index]
								var isPressed: Bool = false

								// Sound Row
								HStack(spacing: 15) {
									VStack {}
										.padding(.horizontal, 2)

									CText(
										text: rowNumber,
										size: isTablet ? 12 : 10,
										color: .white,
										weight: .regular
									)

									// Play button — instantTouch fires at touchesBegan,
									// same timing as the repeat Timer path.
									HStack(spacing: 15) {
										Image(systemName: "play.fill")
											.foregroundColor(.white)
											.font(.system(size: 12))

										CText(
											text: "\(currentSound.text)",
											size: isTablet ? 13 : 11,
											color: .white,
											weight: .regular
										)
									}
									.opacity(isPressed ? 0.7 : 1)
									.padding(.trailing, 20)
									.instantTouch(
										onBegan: {
											if !isPressed {
												playSound(sound: currentSound)
												isPressed = true
											}
										},
										onEnded: {
											isPressed = false
										}
									)

									Spacer()

									// Add
									HStack(spacing: 5) {
										CText(
											text: "Add",
											size: isTablet ? 13 : 11,
											color: .white,
											weight: .bold
										)
										Image(systemName: "plus")
											.foregroundColor(.white)
											.font(.system(size: 10))
											.fontWeight(.bold)
									}
									.frame(minHeight: 45)
									.padding(.horizontal, 10)
									.contentShape(Rectangle())
									.onTapGesture {
										isPresented.toggle()
										addSound(sound: currentSound)
									}
									// .Add
								}
								.background(AppColors.DARKER)
								.cornerRadius(4)
								// .Sound Row
							}
						}
					}
					// .Sound List
				}
				.padding(.horizontal, 20)
				// .Tabs Content
			}
			// .Body

			Spacer()
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.padding(.top, 20)
		.background(AppColors.DARKEST)
		.onAppear {
			loadAllSounds()
		}
	}
}
