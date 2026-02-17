//
//  PadsViewTablet.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 12/06/25.
//

import SwiftUI

struct PadsViewTablet: View {
	@Binding var selectedDevice: DeviceModel
	@Binding var selectedSet: String
	
	// JSON File
	@State private var dataSetsFile: DEVICE_SETS_FILES_ENUM = .dv14_t_data_sets
	
	// Sounds
	@StateObject private var loader = SoundsLoader()
	@State private var soundsByDevice: [SoundModel] = []
	
	// Maker
	@State private var makerEditMode: Bool = false
	@State private var makerIsEditable: Bool = false
	
	// Note Repeat
	@State private var isRepeating: Bool = false

	init(
		selectedDevice: Binding<DeviceModel>,
		selectedSet: Binding<String>
	) {
		_selectedDevice = selectedDevice
		_selectedSet = selectedSet
	}
	
	func setSetFileByDevice(device: DeviceModel = .dv14) {
		switch device {
		case .dv14:
			dataSetsFile = .dv14_t_data_sets
		case .dv55:
			dataSetsFile = .dv55_t_data_sets
		case .dvj:
			dataSetsFile = .dvj_t_data_sets
		case .dv5:
			dataSetsFile = .dv5_t_data_sets
		default:
			dataSetsFile = .dv14_t_data_sets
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
		VStack(spacing: 10) {
			// Note Repeat / Maker Edit
			HStack {
				Spacer()

				RepeatEditButtons(
					isEditDisabled: selectedDevice != .maker,
					isEditing: $makerEditMode,
					isRepeating: $isRepeating,
					selectedDevice: $selectedDevice
				)
			}
			.padding(.trailing, 10)
			// .Note Repeat / Maker Edit

			// Pads Grid
			if selectedDevice != .maker {
				GeometryReader { geometry in
					let screenWidth = geometry.size.width
					let padSize: CGFloat = screenWidth / 4

					let gridSpacing: CGFloat = 10
					let dynamicCols: CGFloat = 3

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
										count: Int(dynamicCols)
									),
									spacing: gridSpacing // Vertical
								) {
									if soundsByDevice.count > 0 {
										ForEach(0..<20) { index in
											if let soundFile = soundsByDevice[safe: index] {
												let trackName = "\(soundFile.name)"
												let trackText = "\(soundFile.text)"
												let trackVolume = Float(soundFile.volume)

												Pad(
													trackName: trackName,
													padText: trackText,
													padDevice: $selectedDevice,
													padVolume: trackVolume,
													padSize: padSize
												)
											}
										}
									}
								}
							}
							.frame(maxWidth: (padSize * dynamicCols) - (gridSpacing - 6))
							// .Dynamics

							// Base
							BasePadsTablet(
								padSize: padSize,
								selectedDevice: $selectedDevice
							)
							// .Base
						}
						.frame(maxWidth: .infinity)

						// Auxiliaries
						AuxiliariesPadsTablet(
							padSize: padSize,
							selectedDevice: $selectedDevice
						)
						// .Auxiliaries
					}
					// .VStack
				}
				// When device changes
				.onChange(of: selectedDevice) { _ in
					// print(selectedDevice.rawValue)
					selectedSet = "Set 1"
					setSetFileByDevice(device: selectedDevice)
					loadSounds(newSet: "Set 1")

					makerEditMode = false
					makerIsEditable = false
				}
				// When set changes
				.onChange(of: selectedSet) { _ in
					loadSounds(newSet: selectedSet)
				}
				// Init
				.onAppear() {
					loadSounds()
				}
				.padding(.horizontal, 10)
			} else {
				MakerView(
					makerSelectedSet: selectedSet,
					isEditing: makerEditMode,
					isEditable: $makerIsEditable
				)
				.onAppear() {
					selectedDevice = .maker
				}
			}
			// .Pads Grid
		}
	}
}
