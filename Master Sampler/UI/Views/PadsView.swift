//
//  PadsView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 5/05/25.
//

import SwiftUI

struct PadsView: View {
	@Binding var selectedDevice: DeviceModel

	// Pad Bank
	@State private var dataSetsFile: DEVICE_SETS_FILES_ENUM = .dv14_data_sets
	@State private var setListButtonsByDevice: [String] = ["Set 1", "Set 2", "Set 3", "Set 4"]
	@State private var selectedSet: String = "Set 1"
	@State private var setListMaker: [String] = [
		"Set 1",
		"Set 2",
		"Set 3",
		"Set 4",
		"Set 5",
		"Set 6",
		"Set 7",
		"Set 8"
	]
	@State private var selectedMakerSet: String = "Set 1"

	// Sounds
	@StateObject private var loader = SoundsLoader()
	@State private var soundsByDevice: [SoundModel] = []

	// When false, pads/banks are hidden while sounds are prewarmed so the
	// first tap never blocks on file I/O.
	@State private var isBankReady = false

	// Maker
	@State private var makerEditMode: Bool = false
	@State private var makerIsEditable: Bool = false

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	init(
		selectedDevice: Binding<DeviceModel>
	) {
		_selectedDevice = selectedDevice
	}

	func setSetFileByDevice(device: DeviceModel = .dv14) {
		switch device {
		case .dv14:
			dataSetsFile = isTablet ? .dv14_t_data_sets : .dv14_data_sets
		case .dv55:
			dataSetsFile = isTablet ? .dv55_t_data_sets : .dv55_data_sets
		case .dvj:
			dataSetsFile = isTablet ? .dvj_t_data_sets  : .dvj_data_sets
		case .dv5:
			dataSetsFile = isTablet ? .dv5_t_data_sets  : .dv5_data_sets
		default:
			dataSetsFile = isTablet ? .dv14_t_data_sets : .dv14_data_sets
		}
	}

	func setSetListButtons(device: DeviceModel = .dv14) {
		// Reset to Set 1
		selectedSet = "Set 1"
		// Load sounds
		loadSounds(newSet: selectedSet)

		// Update SET button list and the sounds filename by selected device
		switch device {
		case .dv14:
			setListButtonsByDevice = ["Set 1", "Set 2", "Set 3", "Set 4", "Set 5"]
		case .dv5:
			setListButtonsByDevice = ["Set 1", "Set 2", "Set 3", "Set 4", "Set 5"]
		case .dv55:
			setListButtonsByDevice = ["Set 1", "Set 2", "Set 3", "Set 4", "Set 5"]
		case .dvj:
			setListButtonsByDevice = ["Set 1", "Set 2", "Set 3", "Set 4", "Set 5"]
		default:
			setListButtonsByDevice = []
		}
	}

	func formatSet(setName: String) -> String {
		let lowercased = setName.lowercased()
		let formatted = lowercased.replacingOccurrences(of: " ", with: "_")

		return formatted
	}

	func loadSounds(newSet: String = "Set 1") {
		let allSounds = loader.loadSets(filename: dataSetsFile)
		soundsByDevice = []
		soundsByDevice = allSounds[formatSet(setName: newSet)] ?? []
	}

	var body: some View {
		GeometryReader { geometry in
			let screenWidth = geometry.size.width
			let buttonWidth = screenWidth / (isTablet ? 7 : 6)

			// Pad Bank
			HStack(alignment: .top) {
				BanksButtons(
					options: selectedDevice != .maker
					? setListButtonsByDevice
					: setListMaker,

					buttonWidth: buttonWidth,

					selectedDevice: $selectedDevice,

					selectedOption: selectedDevice != .maker
					? $selectedSet
					: $selectedMakerSet
				)

				Spacer()

				RepeatEditButtons(
					isEditDisabled: selectedDevice != .maker,
					buttonWidth: buttonWidth,
					isEditing: $makerEditMode,
					selectedDevice: $selectedDevice
				)
			}
			.padding(.horizontal, isTablet ? 0 : 10)
			.frame(maxWidth: .infinity)
			// When device changed
			.onChange(of: selectedDevice) { _ in
				AudioKitPlayerPool.shared.stopAllNoteRepeats()

				isBankReady = false

				setSetListButtons(device: selectedDevice)
				setSetFileByDevice(device: selectedDevice)

				loadSounds(newSet: "Set 1")

				// Prewarm the new device's sounds off the main thread so pad
				// taps only trigger `sampler.play()` (no file I/O).
				let trackNames = soundsByDevice.map { $0.name }
				AudioKitPlayerPool.shared.prewarm(trackNames: trackNames, volume: 1.0) {
					isBankReady = true
				}

				makerEditMode = false
				makerIsEditable = false
			}
			// When set changed
			.onChange(of: selectedSet) { _ in
				AudioKitPlayerPool.shared.stopAllNoteRepeats()

				isBankReady = false

				loadSounds(newSet: selectedSet)

				// Prewarm the new set's sounds off the main thread.
				let trackNames = soundsByDevice.map { $0.name }
				AudioKitPlayerPool.shared.prewarm(trackNames: trackNames, volume: 1.0) {
					isBankReady = true
				}
			}
			// Init
			.onAppear() {
				dataSetsFile = isTablet ? .dv14_t_data_sets : .dv14_data_sets
				setSetListButtons()

				// Prewarm the initial device's sounds so the first tap is instant.
				let trackNames = soundsByDevice.map { $0.name }
				AudioKitPlayerPool.shared.prewarm(trackNames: trackNames, volume: 1.0) {
					isBankReady = true
				}
			}
			// .Pad Bank
		}
		.frame(maxHeight: 50)
		.padding(.bottom, isTablet ? 6 : 0)
		.opacity(isBankReady ? 1 : 0)
		.allowsHitTesting(isBankReady)

		// Pads Grid
		if selectedDevice != .maker {
			if (!isTablet) {
				PadGrid(
					selectedDevice: $selectedDevice,
					selectedSet: $selectedSet,
					sounds: $soundsByDevice
				)
			} else {
				PadGridTablet(
					selectedDevice: $selectedDevice,
					selectedSet: $selectedSet,
					sounds: $soundsByDevice
				)
				.padding(.top, isTablet ? 10 : 0)
			}
		} else {
			MakerView(
				makerSelectedSet: selectedMakerSet,
				isEditing: makerEditMode,
				isEditable: $makerIsEditable
			)
			.padding(.top, isTablet ? 10 : 0)
		}
		// .Pads Grid
	}
}
