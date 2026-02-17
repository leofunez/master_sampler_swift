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
	
	// Maker
	@State private var makerEditMode: Bool = false
	@State private var makerIsEditable: Bool = false
	
	// Note Repeat
	@State private var isRepeating: Bool = false

	init(
		selectedDevice: Binding<DeviceModel>
	) {
		_selectedDevice = selectedDevice
	}
	
	func setSetFileByDevice(device: DeviceModel = .dv14) {
		switch device {
		case .dv14:
			dataSetsFile = .dv14_data_sets
		case .dv55:
			dataSetsFile = .dv55_data_sets
		case .dvj:
			dataSetsFile = .dvj_data_sets
		case .dv5:
			dataSetsFile = .dv5_data_sets
		default:
			dataSetsFile = .dv14_data_sets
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
		// Optimize this to load sounds once
		let allSounds = loader.loadSets(filename: dataSetsFile)
		soundsByDevice = []
		soundsByDevice = allSounds[formatSet(setName: newSet)] ?? []
	}

	var body: some View {
		// Pad Bank
		HStack {
			BanksButtons(
				options: selectedDevice != .maker
				? setListButtonsByDevice
				: setListMaker,

				selectedDevice: $selectedDevice,

				selectedOption: selectedDevice != .maker
				? $selectedSet
				: $selectedMakerSet
			)
			
			Spacer()
			
			RepeatEditButtons(
				isEditDisabled: selectedDevice != .maker,
				isEditing: $makerEditMode,
				isRepeating: $isRepeating,
				selectedDevice: $selectedDevice
			)
		}
		.padding(.horizontal, 10)
		// When device changed
		.onChange(of: selectedDevice) { _ in
			setSetListButtons(device: selectedDevice)
			setSetFileByDevice(device: selectedDevice)
			loadSounds(newSet: "Set 1")
			makerEditMode = false
			makerIsEditable = false
		}
		// When set changed
		.onChange(of: selectedSet) { _ in
			loadSounds(newSet: selectedSet)
		}
		// Init
		.onAppear() {
			setSetListButtons()
		}
		// .Pad Bank

		// Pads Grid
		if selectedDevice != .maker {
			GeometryReader { geometry in
				let screenWidth = geometry.size.width
				let padSize: CGFloat = screenWidth / 3
				
				let gridSpacing: CGFloat = 10
				
				VStack(spacing: 5) {
					HStack(spacing: gridSpacing) {
			
						// Dynamics
						VStack(spacing: 5) {
							BlockTitle(text: "Dynamics")
							
							LazyVGrid(
								columns: Array(
									repeating: GridItem(
										.flexible(),
										spacing: gridSpacing // Horizontal
									),
									count: 2
								),
								spacing: gridSpacing // Vertical
							) {
								if soundsByDevice.count > 0 {
									ForEach(0..<8) { index in
										if let soundFile = soundsByDevice[safe: index] {
											let trackName = "\(soundFile.name)"
											let trackText = "\(soundFile.text)"
											let trackVolume = Float(soundFile.volume)
											
											Pad(
												trackName: trackName,
												padText: trackText,
												padDevice: $selectedDevice,
												padVolume: trackVolume,
												padSize: padSize,
												isRepeating: isRepeating
											)
										}
									}
								}
							}
						}
						.frame(maxWidth: (padSize * 2) - (gridSpacing - 4))
						// .Dynamics
						
						// Base
						BasePads(
							padSize: padSize,
							isRepeating: isRepeating,
							selectedDevice: $selectedDevice
						)
						// .Base
					}
					.frame(maxWidth: .infinity)
					
					// Auxiliaries
					AuxiliariesPads(
						padSize: padSize,
						isRepeating: isRepeating,
						selectedDevice: $selectedDevice
					)
					// .Auxiliaries
				}
				// .VStack
			}
			.padding(.horizontal, 10)
		} else {
			MakerView(
				makerSelectedSet: selectedMakerSet,
				isEditing: makerEditMode,
				isRepeating: isRepeating,
				isEditable: $makerIsEditable
			)
		}
		// .Pads Grid
	}
}
