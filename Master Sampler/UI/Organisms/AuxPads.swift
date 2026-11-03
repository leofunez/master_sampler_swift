//
//  AuxPads.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 20/01/26.
//

import SwiftUI

struct AuxiliariesPads: View {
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
		VStack (spacing: isTablet ? 10 : 4) {
			BlockTitle(text: "Auxiliaries")

			LazyVGrid(
				columns: Array(
					repeating: GridItem(
						.flexible(),
						spacing: 10
					),
					count: 3
				),
				spacing: 10
			) {
				switch selectedDevice {
				case .dv14:
					PadCounter(
						padIndex: "13",
						padSize: padSize,
						padVolume: .constant(1.0)
					)
					Pad(
						trackName: "dv14_conga_reverb_1",
						padText: "Conga Reverb",
						padIndex: "14",
						padDevice: $selectedDevice,
						padVolume: .constant(1.0),
						padSize: padSize
					)
					Pad(
						trackName: "dv14_jungle_1",
						padText: "Jungle",
						padIndex: "15",
						padDevice: $selectedDevice,
						padVolume: .constant(0.98),
						padSize: padSize
					)
				case .dv5:
					Pad(
						trackName: "dv5_dog_1",
						padText: "Dog [1]",
						padIndex: "13",
						padDevice: $selectedDevice,
						padVolume: .constant(0.975),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_vocal_ahh_4",
						padText: "¡Ahh! [4]",
						padIndex: "14",
						padDevice: $selectedDevice,
						padVolume: .constant(0.955),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_dog_10",
						padText: "Dog [10]",
						padIndex: "15",
						padDevice: $selectedDevice,
						padVolume: .constant(0.9),
						padSize: padSize
					)
				case .dv55:
					PadCounter(
						padIndex: "13",
						padSize: padSize,
						padDevice: .dv55,
						showDeviceName: false,
						padVolume: .constant(0.89)
					)
					Pad(
						trackName: "dv55_cuica_2",
						padText: "Cuica [2]",
						padIndex: "14",
						padDevice: $selectedDevice,
						padVolume: .constant(0.8),
						padSize: padSize
					)
					Pad(
						trackName: "dv55_siren_stab_2",
						padText: "Siren Stab [2]",
						padIndex: "15",
						padDevice: $selectedDevice,
						padVolume: .constant(0.82),
						padSize: padSize
					)
				case .dvj:
					PadCounter(
						padIndex: "13",
						padSize: padSize,
						padDevice: .dvj,
						showDeviceName: false,
						padVolume: .constant(0.975)
					)
					Pad(
						trackName: "dvj_vocal_ahh_1",
						padText: "¡Ahh! [1]",
						padIndex: "14",
						padDevice: $selectedDevice,
						padVolume: .constant(0.82),
						padSize: padSize
					)
					Pad(
						trackName: "dvj_cowboy_3",
						padText: "Cowboy [3]",
						padIndex: "15",
						padDevice: $selectedDevice,
						padVolume: .constant(0.97),
						padSize: padSize
					)
				default:
					HStack {
						Text("No pads defined for this model")
							.font(.caption)
					}
				}
			}
		}
	}
}
