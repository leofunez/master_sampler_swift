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

	/// Looks up the pad label from SoundRepository (single source of truth).
	private func padText(for trackName: String) -> String {
		SoundRepository.shared.text(for: selectedDevice, name: trackName)
	}

	/// Looks up the volume from SoundRepository (single source of truth).
	private func padVolume(for trackName: String) -> Float {
		SoundRepository.shared.volume(for: selectedDevice, name: trackName)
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
						padText: padText(for: "dv14_tom_2"),
						padIndex: "04",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv14_tom_2")),
						padSize: padSize
					)
					Pad(
						trackName: "dv14_snare_2",
						padText: padText(for: "dv14_snare_2"),
						padIndex: "08",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv14_snare_2")),
						padSize: padSize
					)
					Pad(
						trackName: "dv14_snare_1",
						padText: padText(for: "dv14_snare_1"),
						padIndex: "12",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv14_snare_1")),
						padSize: padSize
					)
					Pad(
						trackName: "dv14_snare_6",
						padText: padText(for: "dv14_snare_6"),
						padIndex: "16",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv14_snare_6")),
						padSize: padSize
					)
				case .dv5:
					Pad(
						trackName: "dv5_bongo_1",
						padText: padText(for: "dv5_bongo_1"),
						padIndex: "04",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv5_bongo_1")),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_bongo_2",
						padText: padText(for: "dv5_bongo_2"),
						padIndex: "08",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv5_bongo_2")),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_laser_gun",
						padText: padText(for: "dv5_laser_gun"),
						padIndex: "12",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv5_laser_gun")),
						padSize: padSize
					)
					Pad(
						trackName: "dv5_lion",
						padText: padText(for: "dv5_lion"),
						padIndex: "16",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv5_lion")),
						padSize: padSize
					)
				case .dv55:
					Pad(
						trackName: "dv55_timbal_2",
						padText: padText(for: "dv55_timbal_2"),
						padIndex: "04",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv55_timbal_2")),
						padSize: padSize
					)
					Pad(
						trackName: "dv55_snare_1",
						padText: padText(for: "dv55_snare_1"),
						padIndex: "08",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv55_snare_1")),
						padSize: padSize
					)
					Pad(
						trackName: "dv55_snare_3",
						padText: padText(for: "dv55_snare_3"),
						padIndex: "12",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv55_snare_3")),
						padSize: padSize
					)
					Pad(
						trackName: "dv55_snare_6",
						padText: padText(for: "dv55_snare_6"),
						padIndex: "16",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dv55_snare_6")),
						padSize: padSize
					)
				default:
					Pad(
						trackName: "dvj_tom_1",
						padText: padText(for: "dvj_tom_1"),
						padIndex: "04",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dvj_tom_1")),
						padSize: padSize
					)
					Pad(
						trackName: "dvj_snare_7",
						padText: padText(for: "dvj_snare_7"),
						padIndex: "12",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dvj_snare_7")),
						padSize: padSize
					)
					Pad(
						trackName: "dvj_snare_4",
						padText: padText(for: "dvj_snare_4"),
						padIndex: "16",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dvj_snare_4")),
						padSize: padSize
					)
					Pad(
						trackName: "dvj_snare_1",
						padText: padText(for: "dvj_snare_1"),
						padIndex: "08",
						padDevice: $selectedDevice,
						padVolume: .constant(padVolume(for: "dvj_snare_1")),
						padSize: padSize
					)
				}
			}
		}
		.frame(width: padSize, height: padSize * 4)
		.frame(maxWidth: padSize)
	}
}
