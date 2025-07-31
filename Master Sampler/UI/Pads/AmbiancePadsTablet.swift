//
//  AmbiancePadsTablet.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 12/06/25.
//


import SwiftUI

struct AmbiancePadsTablet: View {
	var padSize: CGFloat = 100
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
		BlockTitle()
		
		LazyVGrid(
			columns: Array(
				repeating: GridItem(
					.flexible(),
					spacing: 10
				),
				count: 4
			),
			spacing: 10
		) {
			switch selectedDevice {
			case .dd14:
				CounterPad(
					padSize: padSize,
					showDeviceName: false
				)
				
				Pad(
					trackName: "dd14_jungle",
					padText: "Jungle",
					padDevice: $selectedDevice,
					padVolume: 0.98,
					padSize: padSize,
					isRepeating: isRepeating
				)
				
				Pad(
					trackName: "dd14_applause",
					padText: "Applause",
					padDevice: $selectedDevice,
					padVolume: 0.97,
					padSize: padSize,
					isRepeating: isRepeating
				)
				
				Pad(
					trackName: "dd14_conga_reverb",
					padText: "Conga Reverb",
					padDevice: $selectedDevice,
					padVolume: 1.0,
					padSize: padSize,
					isRepeating: isRepeating
				)
			case .sk5:
				Pad(
					trackName: "sk5_dog_1",
					padText: "Dog [1]",
					padDevice: $selectedDevice,
					padVolume: 0.96,
					padSize: padSize,
					isRepeating: isRepeating
				)
				
				Pad(
					trackName: "sk5_dog_10",
					padText: "Dog [10]",
					padDevice: $selectedDevice,
					padVolume: 0.94,
					padSize: padSize,
					isRepeating: isRepeating
				)
				
				Pad(
					trackName: "sk5_ahuh_4",
					padText: "¡Ah-Uh! [4]",
					padDevice: $selectedDevice,
					padVolume: 0.968,
					padSize: padSize,
					isRepeating: isRepeating
				)
				
				Pad(
					trackName: "sk5_snare",
					padText: "Snare",
					padDevice: $selectedDevice,
					padVolume: 0.98,
					padSize: padSize,
					isRepeating: isRepeating
				)
			case .dd55:
				Pad(
					trackName: "dd55_Hiccup",
					padText: "Hiccup",
					padDevice: $selectedDevice,
					padVolume: 1.0,
					padSize: padSize,
					isRepeating: isRepeating
				)

				Pad(
					trackName: "dd55_Cuica_Hi",
					padText: "Cuica Hi",
					padDevice: $selectedDevice,
					padVolume: 0.93,
					padSize: padSize,
					isRepeating: isRepeating
				)
				
				Pad(
					trackName: "dd55_Kick_2",
					padText: "Kick",
					padDevice: $selectedDevice,
					padVolume: 0.96,
					padSize: padSize,
					isRepeating: isRepeating
				)
				
				Pad(
					trackName: "dd55_Cuica_Low",
					padText: "Cuica Low",
					padDevice: $selectedDevice,
					padVolume: 0.96,
					padSize: padSize,
					isRepeating: isRepeating
				)
			case .djx:
				CounterPad(
					padSize: padSize,
					padDevice: .djx,
					showDeviceName: false
				)

				Pad(
					trackName: "djx_wow",
					padText: "¡Wow!",
					padDevice: $selectedDevice,
					padVolume: 0.91,
					padSize: padSize,
					isRepeating: isRepeating
				)

				Pad(
					trackName: "djx_ahh",
					padText: "¡Ahh! [1]",
					padDevice: $selectedDevice,
					padVolume: 0.94,
					padSize: padSize,
					isRepeating: isRepeating
				)
				
				Pad(
					trackName: "djx_go_1",
					padText: "¡Go! [1]",
					padDevice: $selectedDevice,
					padVolume: 0.95,
					padSize: padSize,
					isRepeating: isRepeating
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
