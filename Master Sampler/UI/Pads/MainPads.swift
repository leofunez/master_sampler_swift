//
//  MainPads.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 26/04/25.
//

import SwiftUI

struct MainPads: View {
	var padSize: CGFloat
	var isRepeating: Bool
	
	@Binding var selectedDevice: DeviceModel
	
	init(
		padSize: CGFloat = 100,
		isRepeating: Bool = false,
		selectedDevice: Binding<DeviceModel>
	) {
		self.padSize = padSize
		self.isRepeating = isRepeating
		self._selectedDevice = selectedDevice
	}

	var body: some View {
		return VStack(spacing: 5) {
			BlockTitle(text: "Base")
			
			LazyVGrid(
				columns: Array(
					repeating: GridItem(
						.flexible(),
						spacing: 10
					),
					count: 1
				),
				spacing: 10
			) {
				switch selectedDevice {
				case .dd14:
					Pad(
						trackName: "dd14_tom_1",
						padText: "Tom [1]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: isRepeating
					)
					
					Pad(
						trackName: "dd14_snare_1",
						padText: "Snare [1]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: isRepeating
					)
					
					Pad(
						trackName: "dd14_snare_2",
						padText: "Snare [2]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: isRepeating
					)
					
					Pad(
						trackName: "dd14_snare_5",
						padText: "Snare [5]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: isRepeating
					)
				case .sk5:
					Pad(
						trackName: "sk5_bongo_hi",
						padText: "Hi Bongo",
						padDevice: $selectedDevice,
						padVolume: 0.96,
						padSize: padSize,
						isRepeating: isRepeating
					)
					
					Pad(
						trackName: "sk5_bongo_low",
						padText: "Low Bongo",
						padDevice: $selectedDevice,
						padVolume: 0.962,
						padSize: padSize,
						isRepeating: isRepeating
					)
					
					Pad(
						trackName: "sk5_laser_gun",
						padText: "Laser Gun",
						padDevice: $selectedDevice,
						padVolume: 0.962,
						padSize: padSize,
						isRepeating: isRepeating
					)
					
					Pad(
						trackName: "sk5_lion",
						padText: "Lion",
						padDevice: $selectedDevice,
						padVolume: 0.98,
						padSize: padSize,
						isRepeating: isRepeating
					)
				case .dd55:
					Pad(
						trackName: "dd55_Timbal_1",
						padText: "Timbal [1]",
						padDevice: $selectedDevice,
						padVolume: 0.97,
						padSize: padSize,
						isRepeating: isRepeating
					)
					
					Pad(
						trackName: "dd55_Snare_5",
						padText: "Snare [5]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: isRepeating
					)
					
					Pad(
						trackName: "dd55_Snare_7",
						padText: "Snare [7]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: isRepeating
					)
					
					Pad(
						trackName: "dd55_Snare_1",
						padText: "Snare [1]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: isRepeating
					)
				default:
					Pad(
						trackName: "dd55_Timbal_1",
						padText: "Timbal",
						padDevice: $selectedDevice,
						padVolume: 0.97,
						padSize: padSize,
						isRepeating: isRepeating
					)
					Pad(
						trackName: "djx_snare_1",
						padText: "Snare [1]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: isRepeating
					)
					
					Pad(
						trackName: "djx_snare_2",
						padText: "Snare [2]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: isRepeating
					)
					
					Pad(
						trackName: "djx_snare_3",
						padText: "Snare [3]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: isRepeating
					)
				}
			}
		}
		.frame(maxWidth: padSize - 8)
	}
}
