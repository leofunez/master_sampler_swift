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

	@Binding var selectedTab: DeviceModel
	@State var allSounds: [String: [SoundModel]] = [:]

	@State private var searchText: String = ""
	@State private var hasSubmittedSearch: Bool = false
	@FocusState private var isSearchFocused: Bool

	let options: [DeviceModel] = DeviceModel.allCases

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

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
		// Dedicated bounded preview pool: first tap on a cold row loads async
		// and plays on completion instead of needing a second tap.
		AudioKitPreviewPool.shared.play(trackName: sound.name, volume: sound.volume)
	}

	// Explicitly submit the search: dismiss the keyboard and show results
	// only when the query meets the 2-char minimum.
	func performSearch() {
		isSearchFocused = false
		if trimmedQuery.count >= 2 {
			hasSubmittedSearch = true
		}
	}

	// Clear the search and return to the tab view.
	func clearSearch() {
		searchText = ""
		hasSubmittedSearch = false
		isSearchFocused = true
	}

	// Trimmed, lowercased search query
	var trimmedQuery: String {
		searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
	}

	// True once the user has explicitly submitted a search with 2+ chars.
	var searchExecuted: Bool {
		hasSubmittedSearch && trimmedQuery.count >= 2
	}

	// Sounds from every device whose name or display text matches the search key.
	// Only populated after an explicit submit — no as-you-type filtering.
	var searchResults: [SoundModel] {
		guard searchExecuted else { return [] }
		return allSounds
			.sorted { $0.key < $1.key }
			.flatMap { $0.value }
			.filter {
				$0.name.lowercased().contains(trimmedQuery) ||
				$0.text.lowercased().contains(trimmedQuery)
			}
	}

	// The tabs are hidden only when the search actually has results
	var showSearchResults: Bool {
		searchExecuted && !searchResults.isEmpty
	}
	
	var isSearchDisabled: Bool {
		!showSearchResults && trimmedQuery.count < 2
	}
	
	let deviceAlias: [String: String] = [
		"dv5" : "Bank 1",
		"dv14": "Bank 2",
		"dv55": "Bank 3",
		"dvj" : "Bank 4",
		"dv21": "Bank 5",
		"dvcl": "Bank 6",
		"dvcz": "Bank 7",
	]

	var body: some View {
		VStack(spacing: 20) {
			// Header
			HStack {
				HStack(spacing: 5) {
					CText(
						text: "Add New Sound →",
						size: 13,
						color: .white,
						weight: .bold
					)
					CText(
						text: "[Bank \(selectedBankOptions[selectedBank] ?? "A") - Pad \(selectedPad + 1)]",
						size: 13,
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
						.font(.system(size: isiPad ? 17 : 15, weight: .medium))
				})
				.padding(10)
			}
			.padding(.horizontal, 20)
			// .Header

			// Search/submit form
			HStack(spacing: 10) {
				ZStack(alignment: .leading) {
					if searchText.isEmpty {
						CText(
							text: "snare, kick, tom, vocal...",
							size: isiPad ? 12 : 12,
							color: AppColors.DARK_TEXT,
							weight: .regular
						)
					}

					TextField("", text: $searchText)
						.textFieldStyle(.plain)
						.foregroundColor(.white)
						.tint(getDeviceColor[selectedTab] ?? AppColors.WHITE)
						.autocorrectionDisabled()
						.textInputAutocapitalization(.never)
						.submitLabel(.search)
						.focused($isSearchFocused)
						.onSubmit {
							performSearch()
						}
				}
				.padding(.horizontal, 15)
				.padding(.vertical, 12)
				.background(AppColors.DARKER)
				.cornerRadius(4)

				Button(action: {
					if showSearchResults {
						clearSearch()
					} else {
						performSearch()
					}
				}, label: {
					HStack(spacing: 5) {
						Image(systemName: showSearchResults ? "xmark" : "magnifyingglass")
							.foregroundColor(AppColors.WHITE.opacity(isSearchDisabled ? 0.4 : 1))
							.font(.system(size: 12))

						CText(
							text: showSearchResults ? "Clear" : "Search",
							size: 12,
							color: (!showSearchResults && trimmedQuery.count < 2)
							? AppColors.WHITE.opacity(isSearchDisabled ? 0.4 : 1)
							: Color.white,
							weight: .bold
						)
					}
				})
				.disabled(!showSearchResults && trimmedQuery.count < 2)
				.padding(.horizontal, 16)
				.padding(.vertical, 14)
				.background(
					(!showSearchResults && trimmedQuery.count < 2)
					? AppColors.DARK
					: (getDeviceColor[selectedTab] ?? AppColors.WHITE)
				)
				.cornerRadius(4)
			}
			.padding(.horizontal, 20)
			// .Search/submit form

			// Body
			if showSearchResults {
				// Search Results
				VStack(alignment: .leading, spacing: 10) {
					CText(
						text: "_\(searchResults.count) sounds",
						size: isiPad ? 12 : 10,
						color: .white,
						weight: .regular
					)

					// Sound List
					ScrollView(showsIndicators: false) {
						VStack(spacing: 8) {
							ForEach(searchResults.indices, id: \.self) { index in
								let rowNumber = index <= 8 ? "0\(index + 1)." : "\(index + 1)."
								let currentSound = searchResults[index]

								// Sound Row
								MakerSoundRow(
									sound: currentSound,
									rowNumber: rowNumber,
									showDevice: true,
									deviceColor: getDeviceColor[currentSound.device] ?? AppColors.WHITE,
									onPlay: { playSound(sound: currentSound) },
									onAdd: {
										isPresented.toggle()
										addSound(sound: currentSound)
									}
								)
								// .Sound Row
							}
						}
					}
					// .Sound List
				}
				.padding(.horizontal, 20)
				// .Search Results
			} else {
				VStack(spacing: 30) {
					// Tab Buttons
					ScrollView(.horizontal, showsIndicators: false) {
						HStack(spacing: 0) {
							ForEach(options, id: \.self) { device in
								if device.rawValue != "maker" {
									let deviceName = device.rawValue
									let isTabActive = selectedTab == device

									VStack {
										CText(
											text: deviceAlias[String(deviceName)] ?? "\(deviceName)",
											size: isiPad ? 12 : 12,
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
											.foregroundStyle(getDeviceColor[selectedTab] ?? AppColors.WHITE),
										alignment: .bottom
									)
									.onTapGesture {
										selectedTab = device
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
						if searchExecuted {
							// Search executed but has no matches —
							// keep the tab buttons visible.
							CText(
								text: "_No sounds found",
								size: 12,
								color: AppColors.DARK_TEXT,
								weight: .regular
							)
							.frame(maxWidth: .infinity, alignment: .center)
							.padding(.top, 40)
						} else {
							let currentSounds = allSounds[selectedTab.rawValue] ?? []

							CText(
								text: "_\(currentSounds.count) sounds",
								size: isiPad ? 12 : 10,
								color: .white,
								weight: .regular
							)

							// Sound List
							ScrollView(showsIndicators: false) {
								VStack(spacing: 8) {
									ForEach(0..<currentSounds.count, id: \.self) { index in
										let rowNumber = index <= 8 ? "0\(index + 1)." : "\(index + 1)."
										let currentSound = currentSounds[index]

										// Sound Row
										MakerSoundRow(
											sound: currentSound,
											rowNumber: rowNumber,
											showDevice: false,
											deviceColor: getDeviceColor[currentSound.device] ?? AppColors.WHITE,
											onPlay: { playSound(sound: currentSound) },
											onAdd: {
												isPresented.toggle()
												addSound(sound: currentSound)
											}
										)
										// .Sound Row
									}
								}
							}
							// .Sound List
						}
					}
					.padding(.horizontal, 20)
					// .Tabs Content
				}
			}
			// .Body

			Spacer()
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.padding(.top, 20)
		.background(AppColors.DARKEST)
		.onAppear {
			loadAllSounds()

			// Auto-focus the search field so the keyboard appears immediately
			// when the modal opens no extra tap needed to start searching.
			DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
				isSearchFocused = true
			}
		}
	}
}
