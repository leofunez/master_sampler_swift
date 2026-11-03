//
//  PadGridTablet.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 17/02/26.
//

import SwiftUI

struct PadGridTablet: View {
	@Binding var selectedDevice: DeviceModel
	@Binding var selectedSet: String
	@Binding var sounds: [SoundModel]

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
		case 2:
			return "03"
		// Row 2
		case 3:
			return "05"
		case 4:
			return "06"
		case 5:
			return "07"
		// Row 3
		case 6:
			return "09"
		case 7:
			return "10"
		case 8:
			return "11"
		// Row 4
		case 9:
			return "13"
		case 10:
			return "14"
		case 11:
			return "15"
		// _
		default:
			return "01"
		}
	}

	var body: some View {
		VStack(spacing: 0) {
			// GeometryReader
			GeometryReader { geometry in
				let screenWidth = geometry.size.width

				let gridSpacing: CGFloat = 20
				let dynamicCols: CGFloat = 3

				let padSize: CGFloat = (screenWidth - 60) / 4

				let baseWidth = padSize
				let dynamicsWidth = (screenWidth - baseWidth) - gridSpacing
				let auxiliariesWidth = dynamicsWidth + baseWidth + gridSpacing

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
								if sounds.count > 0 {
									ForEach(0..<20) { index in
										if let soundFile = sounds[safe: index] {
											let trackName = "\(soundFile.name)"
											let trackText = "\(soundFile.text)"
											//let trackVolume = Float(soundFile.volume)

											Pad(
												trackName: trackName,
												padText: trackText,
												padIndex: getPadIndex(index: index),
												padDevice: $selectedDevice,
												padVolume: $sounds[index].volume,
												padSize: padSize
											)
										}
									}
								}
							}
						}
						.frame(width: dynamicsWidth)
						// .Dynamics

						// Base
						BasePadsTablet(
							padSize: padSize,
							selectedDevice: $selectedDevice
						)
						.frame(width: baseWidth)
						// .Base
					}
					.frame(width: screenWidth)

					// Auxiliaries
					AuxiliariesPadsTablet(
						padSize: padSize,
						selectedDevice: $selectedDevice
					)
					.frame(width: auxiliariesWidth)
					// .Auxiliaries
				}
				.frame(maxWidth: .infinity)
				// .VStack
			}
			// .GeometryReader
		}
	}
}
