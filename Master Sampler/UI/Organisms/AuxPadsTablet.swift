//
//  AuxPadsTablet.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 20/01/26.
//

import SwiftUI

struct AuxiliariesPadsTablet: View {
	var padSize: CGFloat = 100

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
			BlockTitle()
			
			HStack(spacing: 20) {
				switch selectedDevice {
				case .dv14:
					PadCounter(
						padIndex: "17",
						padSize: padSize,
						showDeviceName: false
					)
					Pad(
						trackName: "dv14_jungle_1",
						padText: "Jungle",
						padIndex: "18",
						padDevice: $selectedDevice,
						padVolume: 0.98,
						padSize: padSize
					)
					Pad(
						trackName: "dv14_conga_reverb_1",
						padText: "Conga Reverb",
						padIndex: "19",
						padDevice: $selectedDevice,
						padVolume: 1.0,
						padSize: padSize
					)
					Pad(
						trackName: "dv14_applause",
						padText: "Applause",
						padIndex: "20",
						padDevice: $selectedDevice,
						padVolume: 0.97,
						padSize: padSize
					)
				case .dv5:
					Pad(
						trackName: "dv5_dog_1",
						padText: "Dog [1]",
						padIndex: "17",
						padDevice: $selectedDevice,
						padVolume: 0.975,
						padSize: padSize
					)
					Pad(
						trackName: "dv5_dog_1_x2",
						padText: "Dog_x2 [1]",
						padIndex: "18",
						padDevice: $selectedDevice,
						padVolume: 0.945,
						padSize: padSize
					)
					Pad(
						trackName: "dv5_beep_voice_2",
						padText: "Beep Voice [2]",
						padIndex: "19",
						padDevice: $selectedDevice,
						padVolume: 0.985,
						padSize: padSize
					)
					Pad(
						trackName: "dv5_dog_10",
						padText: "Dog [10]",
						padIndex: "20",
						padDevice: $selectedDevice,
						padVolume: 0.94,
						padSize: padSize
					)
				case .dv55:
					PadCounter(
						padIndex: "17",
						padSize: padSize,
						padDevice: .dv55,
						padVolume: 0.97,
						showDeviceName: false
					)
					Pad(
						trackName: "dv55_cuica_2",
						padText: "Cuica [2]",
						padIndex: "18",
						padDevice: $selectedDevice,
						padVolume: 0.95,
						padSize: padSize
					)
					Pad(
						trackName: "dv55_vocal_11",
						padText: "Vocal [11]",
						padIndex: "19",
						padDevice: $selectedDevice,
						padVolume: 0.96,
						padSize: padSize
					)
					Pad(
						trackName: "dv55_siren_stab_2",
						padText: "Siren Stab [2]",
						padIndex: "20",
						padDevice: $selectedDevice,
						padVolume: 0.95,
						padSize: padSize
					)
				case .dvj:
					PadCounter(
						padIndex: "17",
						padSize: padSize,
						padDevice: .dvj,
						padVolume: 0.975,
						showDeviceName: false
					)
					Pad(
						trackName: "dvj_vocal_go_6",
						padText: "¡Go! [6]",
						padIndex: "18",
						padDevice: $selectedDevice,
						padVolume: 0.97,
						padSize: padSize
					)
					Pad(
						trackName: "dvj_vocal_ahh_1",
						padText: "¡Ahh! [1]",
						padIndex: "19",
						padDevice: $selectedDevice,
						padVolume: 0.945,
						padSize: padSize
					)
					Pad(
						trackName: "dvj_eagle_2",
						padText: "Eagle [2]",
						padIndex: "20",
						padDevice: $selectedDevice,
						padVolume: 0.98,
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
