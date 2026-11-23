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

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	init(
		padSize: CGFloat = 100,
		selectedDevice: Binding<DeviceModel>
	) {
		self.padSize = padSize
		self._selectedDevice = selectedDevice
	}

	/// Looks up the pad label from SoundRepository (single source of truth).
	private func padText(for trackName: String) -> String {
		SoundRepository.shared.text(for: selectedDevice, name: trackName)
	}

	/// Looks up the volume from SoundRepository (single source of truth).
	private func padVolume(for trackName: String) -> Float {
		SoundRepository.shared.volume(for: selectedDevice, name: trackName)
	}

	var body: some View {
		VStack (spacing: isiPad ? 10 : 4) {
			BlockTitle(text: "Auxiliaries")

			HStack(spacing: 20) {
				switch selectedDevice {
				case .dv14:
					PadCounter(
						padIndex: "17",
						padSize: padSize,
						showDeviceName: false,
						padVolume: .constant(1.1)
					)
					Pad(
						trackName: "dv14_applause",
						padText: padText(for: "dv14_applause"),
						padIndex: "18",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv14_applause")),
						padSize: padSize
					)
					Pad(
						trackName: "dv14_conga_reverb_1",
						padText: padText(for: "dv14_conga_reverb_1"),
						padIndex: "19",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv14_conga_reverb_1")),
						padSize: padSize
					)
					Pad(
						trackName: "dv14_jungle_1",
						padText: padText(for: "dv14_jungle_1"),
						padIndex: "20",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv14_jungle_1")),
						padSize: padSize
					)
				case .dv5:
					Pad(
						trackName: "dv5_dog_1",
						padText: padText(for: "dv5_dog_1"),
						padIndex: "17",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv5_dog_1")),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_laser_gun_4",
						padText: padText(for: "dv5_laser_gun_4"),
						padIndex: "18",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv5_laser_gun_4")),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_vocal_ahh_4",
						padText: padText(for: "dv5_vocal_ahh_4"),
						padIndex: "19",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv5_vocal_ahh_4")),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_dog_10",
						padText: padText(for: "dv5_dog_10"),
						padIndex: "20",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv5_dog_10")),
						padSize: padSize
					)
				case .dv55:
					PadCounter(
						padIndex: "17",
						padSize: padSize,
						padDevice: .dv55,
						showDeviceName: false,
						padVolume: .constant(0.89)
					)
					Pad(
						trackName: "dv55_rimshot_2",
						padText: padText(for: "dv55_rimshot_2"),
						padIndex: "18",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv55_rimshot_2")),
						padSize: padSize
					)
					Pad(
						trackName: "dv55_cuica_2",
						padText: padText(for: "dv55_cuica_2"),
						padIndex: "19",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv55_cuica_2")),
						padSize: padSize
					)
					Pad(
						trackName: "dv55_siren_stab_2",
						padText: padText(for: "dv55_siren_stab_2"),
						padIndex: "20",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv55_siren_stab_2")),
						padSize: padSize
					)
				case .dvj:
					PadCounter(
						padIndex: "17",
						padSize: padSize,
						padDevice: .dvj,
						showDeviceName: false,
						padVolume: .constant(0.975)
					)
					Pad(
						trackName: "dvj_eagle_2",
						padText: padText(for: "dvj_eagle_2"),
						padIndex: "18",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dvj_eagle_2")),
						padSize: padSize
					)
					Pad(
						trackName: "dvj_vocal_ahh_1",
						padText: padText(for: "dvj_vocal_ahh_1"),
						padIndex: "19",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dvj_vocal_ahh_1")),
						padSize: padSize
					)
					Pad(
						trackName: "dvj_cowboy_3",
						padText: padText(for: "dvj_cowboy_3"),
						padIndex: "20",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dvj_cowboy_3")),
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
