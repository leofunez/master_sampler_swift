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
	
	var isRepeating: Bool
	
	init(
		selectedDevice: Binding<DeviceModel>,
		selectedSet: Binding<String>,
		sounds: Binding<[SoundModel]>,
		isRepeating: Bool = false
	) {
		_selectedDevice = selectedDevice
		_selectedSet = selectedSet
		_sounds = sounds
		self.isRepeating = isRepeating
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
							if sounds.count > 0 {
								ForEach(Array(sounds.prefix(8).enumerated()), id: \.element.id) { index, soundFile in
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
					.frame(width: dynamicsWidth)
					// .Dynamics
					
					// Base
					BasePads(
						padSize: padSize,
						isRepeating: isRepeating,
						selectedDevice: $selectedDevice
					)
					.frame(width: baseWidth)
					// .Base
				}
				.frame(width: screenWidth)
				
				// Auxiliaries
				AuxiliariesPads(
					padSize: padSize,
					isRepeating: isRepeating,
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
