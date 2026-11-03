//
//  BasePadsTablet.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 20/01/26.
//

import SwiftUI

struct BasePadsTablet: View {
	var padSize: CGFloat = 100

	@Binding var selectedDevice: DeviceModel

	init(
		padSize: CGFloat = 100,
		selectedDevice: Binding<DeviceModel>
	) {
		self.padSize = padSize
		self._selectedDevice = selectedDevice
	}

	var body: some View {
		return VStack(spacing: 5) {
			BlockTitle(text: "Base")
				.frame(width: padSize - 20)

			VStack(spacing: 20) {
				switch selectedDevice {
				case .dv14:
					Pad(
						trackName: "dv14_tom_2",
						padText: "Tom [2]",
						padIndex: "04",
						padDevice: $selectedDevice,
						padVolume: .constant(1.0),
						padSize: padSize
					)
					Pad(
						trackName: "dv14_snare_1",
						padText: "Snare [1]",
						padIndex: "08",
						padDevice: $selectedDevice,
						padVolume: .constant(0.99),
						padSize: padSize
					)
					Pad(
						trackName: "dv14_snare_2",
						padText: "Snare [2]",
						padIndex: "12",
						padDevice: $selectedDevice,
						padVolume: .constant(1.2),
						padSize: padSize
					)
					Pad(
						trackName: "dv14_snare_6",
						padText: "Snare [6]",
						padIndex: "16",
						padDevice: $selectedDevice,
						padVolume: .constant(0.978),
						padSize: padSize
					)
				case .dv5:
					Pad(
						trackName: "dv5_bongo_1",
						padText: "Bongo [1]",
						padIndex: "04",
						padDevice: $selectedDevice,
						padVolume: .constant(1.1),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_bongo_2",
						padText: "Bongo [2]",
						padIndex: "08",
						padDevice: $selectedDevice,
						padVolume: .constant(1.1),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_laser_gun",
						padText: "Laser Gun",
						padIndex: "12",
						padDevice: $selectedDevice,
						padVolume: .constant(0.85),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_lion",
						padText: "Lion",
						padIndex: "16",
						padDevice: $selectedDevice,
						padVolume: .constant(0.85),
						padSize: padSize
					)
				case .dv55:
					Pad(
						trackName: "dv55_timbal_2",
						padText: "Timbal [2]",
						padIndex: "04",
						padDevice: $selectedDevice,
						padVolume: .constant(0.975),
						padSize: padSize
					)
					Pad(
						trackName: "dv55_snare_1",
						padText: "Snare [1]",
						padIndex: "08",
						padDevice: $selectedDevice,
						padVolume: .constant(1.0),
						padSize: padSize
					)
					Pad(
						trackName: "dv55_snare_2",
						padText: "Snare [2]",
						padIndex: "12",
						padDevice: $selectedDevice,
						padVolume: .constant(0.975),
						padSize: padSize
					)
					Pad(
						trackName: "dv55_snare_6",
						padText: "Snare [6]",
						padIndex: "16",
						padDevice: $selectedDevice,
						padVolume: .constant(0.985),
						padSize: padSize
					)
				default:
					Pad(
						trackName: "dvj_tom_2",
						padText: "Tom [2]",
						padIndex: "04",
						padDevice: $selectedDevice,
						padVolume: .constant(0.92),
						padSize: padSize
					)
					Pad(
						trackName: "dvj_snare_3",
						padText: "Snare [3]",
						padIndex: "08",
						padDevice: $selectedDevice,
						padVolume: .constant(0.995),
						padSize: padSize
					)
					Pad(
						trackName: "dvj_snare_7",
						padText: "Snare [7]",
						padIndex: "12",
						padDevice: $selectedDevice,
						padVolume: .constant(1.1),
						padSize: padSize
					)
					Pad(
						trackName: "dvj_snare_1",
						padText: "Snare [1]",
						padIndex: "16",
						padDevice: $selectedDevice,
						padVolume: .constant(1.1),
						padSize: padSize
					)
				}
			}
		}
		.frame(width: padSize, height: padSize * 4)
		.frame(maxWidth: padSize)
	}
}
