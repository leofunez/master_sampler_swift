//
//  BasePads.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 20/01/26.
//

import SwiftUI

struct BasePads: View {
	var padSize: CGFloat

	@Binding var selectedDevice: DeviceModel

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	init(
		padSize: CGFloat = 100,
		selectedDevice: Binding<DeviceModel>
	) {
		self.padSize = padSize
		self._selectedDevice = selectedDevice
	}

	var body: some View {
		return VStack(spacing: isTablet ? 10 : 4) {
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
						padIndex: "03",
						padDevice: $selectedDevice,
						padVolume: .constant(1.2),
						padSize: padSize
					)
					Pad(
						trackName: "dv14_snare_2",
						padText: "Snare [2]",
						padIndex: "09",
						padDevice: $selectedDevice,
						padVolume: .constant(1.2),
						padSize: padSize
					)
					Pad(
						trackName: "dv14_snare_1",
						padText: "Snare [1]",
						padIndex: "06",
						padDevice: $selectedDevice,
						padVolume: .constant(0.99),
						padSize: padSize
					)
					Pad(
						trackName: "dv14_snare_6",
						padText: "Snare [6]",
						padIndex: "12",
						padDevice: $selectedDevice,
						padVolume: .constant(0.978),
						padSize: padSize
					)
				case .dv5:
					Pad(
						trackName: "dv5_bongo_1",
						padText: "Bongo [1]",
						padIndex: "03",
						padDevice: $selectedDevice,
						padVolume: .constant(1.1),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_bongo_2",
						padText: "Bongo [2]",
						padIndex: "06",
						padDevice: $selectedDevice,
						padVolume: .constant(1.1),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_laser_gun",
						padText: "Laser Gun",
						padIndex: "09",
						padDevice: $selectedDevice,
						padVolume: .constant(0.85),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_lion",
						padText: "Lion",
						padIndex: "12",
						padDevice: $selectedDevice,
						padVolume: .constant(0.85),
						padSize: padSize
					)
				case .dv55:
					Pad(
						trackName: "dv55_timbal_2",
						padText: "Timbal [2]",
						padIndex: "03",
						padDevice: $selectedDevice,
						padVolume: .constant(0.975),
						padSize: padSize
					)
					Pad(
						trackName: "dv55_snare_1",
						padText: "Snare [1]",
						padIndex: "06",
						padDevice: $selectedDevice,
						padVolume: .constant(1.0),
						padSize: padSize
					)
					Pad(
						trackName: "dv55_snare_2",
						padText: "Snare [2]",
						padIndex: "09",
						padDevice: $selectedDevice,
						padVolume: .constant(0.975),
						padSize: padSize
					)
					Pad(
						trackName: "dv55_snare_6",
						padText: "Snare [6]",
						padIndex: "12",
						padDevice: $selectedDevice,
						padVolume: .constant(0.985),
						padSize: padSize
					)
				default:
					Pad(
						trackName: "dvj_tom_2",
						padText: "Tom [2]",
						padIndex: "03",
						padDevice: $selectedDevice,
						padVolume: .constant(1.2),
						padSize: padSize
					)
					Pad(
						trackName: "dvj_snare_3",
						padText: "Snare [3]",
						padIndex: "06",
						padDevice: $selectedDevice,
						padVolume: .constant(0.995),
						padSize: padSize
					)
					Pad(
						trackName: "dvj_snare_7",
						padText: "Snare [7]",
						padIndex: "09",
						padDevice: $selectedDevice,
						padVolume: .constant(1.1),
						padSize: padSize
					)
					Pad(
						trackName: "dvj_snare_1",
						padText: "Snare [1]",
						padIndex: "12",
						padDevice: $selectedDevice,
						padVolume: .constant(1.1),
						padSize: padSize
					)
				}
			}
		}
		.frame(maxWidth: padSize - 8)
	}
}
