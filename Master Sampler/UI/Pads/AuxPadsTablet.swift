//
//  AuxPadsTablet.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 20/01/26.
//

import SwiftUI

struct AuxiliariesPadsTablet: View {
	var padSize: CGFloat = 100
	@Binding var isRepeating: Bool

	@Binding var selectedDevice: DeviceModel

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
		BlockTitle()
		
		HStack(spacing: 20) {
			switch selectedDevice {
			case .dv14:
				CounterPad(
					padSize: padSize,
					showDeviceName: false
				)
				Pad(
					trackName: "dv14_jungle_1",
					padText: "Jungle",
					padDevice: $selectedDevice,
					padVolume: 0.98,
					padSize: padSize,
					isRepeating: $isRepeating
				)
				Pad(
					trackName: "dv14_conga_reverb_1",
					padText: "Conga Reverb",
					padDevice: $selectedDevice,
					padVolume: 1.1,
					padSize: padSize,
					isRepeating: $isRepeating
				)
				Pad(
					trackName: "dv14_applause",
					padText: "Applause",
					padDevice: $selectedDevice,
					padVolume: 0.97,
					padSize: padSize,
					isRepeating: $isRepeating
				)
			case .dv5:
				Pad(
					trackName: "dv5_dog_1",
					padText: "Dog [1]",
					padDevice: $selectedDevice,
					padVolume: 0.975,
					padSize: padSize,
					isRepeating: $isRepeating
				)
				Pad(
					trackName: "dv5_dog_1_x2",
					padText: "Dog_x2 [1]",
					padDevice: $selectedDevice,
					padVolume: 0.945,
					padSize: padSize,
					isRepeating: $isRepeating
				)
				Pad(
					trackName: "dv5_beep_voice_2",
					padText: "Beep Voice [2]",
					padDevice: $selectedDevice,
					padVolume: 0.985,
					padSize: padSize,
					isRepeating: $isRepeating
				)
				Pad(
					trackName: "dv5_dog_10",
					padText: "Dog [10]",
					padDevice: $selectedDevice,
					padVolume: 0.94,
					padSize: padSize,
					isRepeating: $isRepeating
				)
			case .dv55:
				CounterPad(
					padSize: padSize,
					padDevice: .dv55,
					padVolume: 0.97,
					showDeviceName: false
				)
				Pad(
					trackName: "dv55_cuica_2",
					padText: "Cuica [2]",
					padDevice: $selectedDevice,
					padVolume: 0.95,
					padSize: padSize,
					isRepeating: $isRepeating
				)
				Pad(
					trackName: "dv55_vocal_11",
					padText: "Vocal [11]",
					padDevice: $selectedDevice,
					padVolume: 0.96,
					padSize: padSize,
					isRepeating: $isRepeating
				)
				Pad(
					trackName: "dv55_siren_stab_2",
					padText: "Siren Stab [2]",
					padDevice: $selectedDevice,
					padVolume: 0.95,
					padSize: padSize,
					isRepeating: $isRepeating
				)
			case .dvj:
				CounterPad(
					padSize: padSize,
					padDevice: .dvj,
					padVolume: 0.975,
					showDeviceName: false
				)
				Pad(
					trackName: "dvj_vocal_go_6",
					padText: "¡Go! [6]",
					padDevice: $selectedDevice,
					padVolume: 0.97,
					padSize: padSize,
					isRepeating: $isRepeating
				)
				Pad(
					trackName: "dvj_vocal_ahh_1",
					padText: "¡Ahh! [1]",
					padDevice: $selectedDevice,
					padVolume: 0.945,
					padSize: padSize,
					isRepeating: $isRepeating
				)
				Pad(
					trackName: "dvj_eagle_2",
					padText: "Eagle [2]",
					padDevice: $selectedDevice,
					padVolume: 0.98,
					padSize: padSize,
					isRepeating: $isRepeating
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
