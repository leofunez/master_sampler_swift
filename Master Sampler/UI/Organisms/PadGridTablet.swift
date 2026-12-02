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
			// Unreachable with current data: the grid renders at most 12
			// pads (12 sounds per tablet set, prefix(20)), fully covered
			// by the cases above. Defensive: a letter-prefixed key can
			// never collide with the digit-only mapped pad keys
			// ("01"–"20"), so a future set with 13+ sounds can't make two
			// pads share one HeldPadsState key and block each other.
			return "g\(index)"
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
									ForEach(Array(sounds.prefix(20).enumerated()), id: \.element.id) { index, soundFile in
										let trackName = "\(soundFile.name)"
										let trackText = "\(soundFile.text)"
										let trackVolume = Float(soundFile.volume)

										Pad(
											trackName: trackName,
											padText: trackText,
											padIndex: getPadIndex(index: index),
											padDevice: $selectedDevice,
											padVolume: .constant(trackVolume),
											padSize: padSize
										)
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
