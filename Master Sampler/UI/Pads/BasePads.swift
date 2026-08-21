//
//  BasePads.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 20/01/26.
//

import SwiftUI

struct BasePads: View {
	var padSize: CGFloat
	@Binding var isRepeating: Bool

	@Binding var selectedDevice: DeviceModel

	//private var padPlayer: AudioKitPlayer

	init(
		padSize: CGFloat = 100,
		isRepeating: Binding<Bool> = .constant(false),
		selectedDevice: Binding<DeviceModel>
	) {
		self.padSize = padSize
		self._isRepeating = isRepeating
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
				case .dv14:
					Pad(
						trackName: "dv14_tom_2",
						padText: "Tom [2]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: $isRepeating
					)
					Pad(
						trackName: "dv14_snare_1",
						padText: "Snare [1]",
						padDevice: $selectedDevice,
						padVolume: 0.99,
						padSize: padSize,
						isRepeating: $isRepeating
					)
					Pad(
						trackName: "dv14_snare_2",
						padText: "Snare [2]",
						padDevice: $selectedDevice,
						padVolume: 0.98,
						padSize: padSize,
						isRepeating: $isRepeating
					)
					Pad(
						trackName: "dv14_snare_6",
						padText: "Snare [9]",
						padDevice: $selectedDevice,
						padVolume: 0.978,
						padSize: padSize,
						isRepeating: $isRepeating
					)
				case .dv5:
					Pad(
						trackName: "dv5_bongo_1",
						padText: "Bongo [1]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: $isRepeating
					)
					Pad(
						trackName: "dv5_bongo_2",
						padText: "Bongo [2]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: $isRepeating
					)
					Pad(
						trackName: "dv5_laser_gun",
						padText: "Laser Gun",
						padDevice: $selectedDevice,
						padVolume: 0.945,
						padSize: padSize,
						isRepeating: $isRepeating
					)
					Pad(
						trackName: "dv5_lion",
						padText: "Lion",
						padDevice: $selectedDevice,
						padVolume: 0.955,
						padSize: padSize,
						isRepeating: $isRepeating
					)
				case .dv55:
					Pad(
						trackName: "dv55_timbal_2",
						padText: "Timbal [2]",
						padDevice: $selectedDevice,
						padVolume: 0.975,
						padSize: padSize,
						isRepeating: $isRepeating
					)
					Pad(
						trackName: "dv55_snare_1",
						padText: "Snare [1]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: $isRepeating
					)
					Pad(
						trackName: "dv55_snare_2",
						padText: "Snare [2]",
						padDevice: $selectedDevice,
						padVolume: 0.975,
						padSize: padSize,
						isRepeating: $isRepeating
					)
					Pad(
						trackName: "dv55_snare_6",
						padText: "Snare [6]",
						padDevice: $selectedDevice,
						padVolume: 0.985,
						padSize: padSize,
						isRepeating: $isRepeating
					)
				default:
					Pad(
						trackName: "dvj_tom_1",
						padText: "Tom [1]",
						padDevice: $selectedDevice,
						padVolume: 0.97,
						padSize: padSize,
						isRepeating: $isRepeating
					)
					Pad(
						trackName: "dvj_snare_3",
						padText: "Snare [3]",
						padDevice: $selectedDevice,
						padVolume: 0.995,
						padSize: padSize,
						isRepeating: $isRepeating
					)
					Pad(
						trackName: "dvj_snare_7",
						padText: "Snare [7]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: $isRepeating
					)
					Pad(
						trackName: "dvj_snare_1",
						padText: "Snare [1]",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize,
						isRepeating: $isRepeating
					)
				}
			}
		}
		.frame(maxWidth: padSize - 8)
	}
}
