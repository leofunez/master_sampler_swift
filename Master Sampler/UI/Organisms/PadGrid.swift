//
//  PadGrid.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 17/02/26.
//

import SwiftUI

struct PadGrid: View {
	@Binding var selectedDevice: DeviceModel
	@Binding var selectedSet: String
	@Binding var sounds: [SoundModel]
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	init(
		selectedDevice: Binding<DeviceModel>,
		selectedSet: Binding<String>,
		sounds: Binding<[SoundModel]>
	) {
		_selectedDevice = selectedDevice
		_selectedSet = selectedSet
		_sounds = sounds
	}
	
	func getPadIndex(index: Int) -> String {
		switch index {
		// Row 1
		case 0:
			return "01"
		case 1:
			return "02"
		// Row 2
		case 2:
			return "04"
		case 3:
			return "05"
		// Row 3
		case 4:
			return "07"
		case 5:
			return "08"
		// Row 4
		case 6:
			return "10"
		case 7:
			return "11"
		// _
		default:
			return "01"
		}
	}

	var body: some View {
		// GeometryReader
		GeometryReader { geometry in
			let screenWidth = geometry.size.width

			let gridSpacing: CGFloat = 10
			let dynamicCols: CGFloat = 2

			let padSize: CGFloat = (screenWidth - 20) / 3

			let baseWidth = padSize
			let dynamicsWidth = (screenWidth - baseWidth) - gridSpacing
			let auxiliariesWidth = dynamicsWidth + baseWidth + gridSpacing

			VStack(spacing: 5) {
				HStack(spacing: gridSpacing) {

					// Dynamics
					VStack(spacing: isTablet ? 10 : 4) {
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
							if sounds.count > 0 {
								ForEach(Array(sounds.prefix(8).enumerated()), id: \.element.id) { index, soundFile in
									let trackName = "\(soundFile.name)"
									let trackText = "\(soundFile.text)"
									let trackVolume = Float(soundFile.volume)

									Pad(
										trackName: trackName,
										padText: trackText,
										padIndex: getPadIndex(index: index), //"\(index)"
										padDevice: $selectedDevice,
										padVolume: $sounds[index].volume,
										padSize: padSize
									)
								}
							}
						}
					}
					.frame(width: dynamicsWidth)
					// .Dynamics

					// Base
					BasePads(
						padSize: padSize,
						selectedDevice: $selectedDevice
					)
					.frame(width: baseWidth)
					// .Base
				}
				.frame(width: screenWidth)

				// Auxiliaries
				AuxiliariesPads(
					padSize: padSize,
					selectedDevice: $selectedDevice
				)
				.frame(width: auxiliariesWidth)
				// .Auxiliaries
			}
			// .VStack
		}
		.padding(.horizontal, 10)
		// .GeometryReader
	}
}
