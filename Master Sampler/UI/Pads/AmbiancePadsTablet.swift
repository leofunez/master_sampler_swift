//
//  AmbiancePadsTablet.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 12/06/25.
//


import SwiftUI

struct AmbiancePadsTablet: View {
	var padSize: CGFloat = 100
	
	@Binding var selectedDevice: DeviceModel
	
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
					padSize: padSize
				)
				
				Pad(
					trackName: "dd14_jungle",
					padText: "Jungle",
					padDevice: $selectedDevice,
					padVolume: 0.98,
					padSize: padSize
				)
				
				Pad(
					trackName: "dd14_applause",
					padText: "Applause",
					padDevice: $selectedDevice,
					padVolume: 0.97,
					padSize: padSize
				)
				
				Pad(
					trackName: "dd14_conga_reverb",
					padText: "Conga Reverb",
					padDevice: $selectedDevice,
					padVolume: 1.0,
					padSize: padSize
				)
			case .sk5:
				Pad(
					trackName: "sk5_dog_1",
					padText: "Dog [1]",
					padDevice: $selectedDevice,
					padVolume: 0.95,
					padSize: padSize
				)
				
				Pad(
					trackName: "sk5_dog_10",
					padText: "Dog [10]",
					padDevice: $selectedDevice,
					padVolume: 0.94,
					padSize: padSize
				)
				
				Pad(
					trackName: "sk5_beep_voice",
					padText: "Beep-Tune Low",
					padDevice: $selectedDevice,
					padVolume: 0.98,
					padSize: padSize
				)
				
				Pad(
					trackName: "sk5_snare",
					padText: "Snare",
					padDevice: $selectedDevice,
					padVolume: 0.98,
					padSize: padSize
				)
			case .dd55:
				Pad(
					trackName: "dd55_Hiccup",
					padText: "Hiccup",
					padDevice: $selectedDevice,
					padVolume: 1.0,
					padSize: padSize
				)

				Pad(
					trackName: "dd55_Cuica_Hi",
					padText: "Cuica Hi",
					padDevice: $selectedDevice,
					padVolume: 0.93,
					padSize: padSize
				)
				
				Pad(
					trackName: "dd55_Kick_2",
					padText: "Kick",
					padDevice: $selectedDevice,
					padVolume: 0.96,
					padSize: padSize
				)
				
				Pad(
					trackName: "dd55_Cuica_Low",
					padText: "Cuica Low",
					padDevice: $selectedDevice,
					padVolume: 0.96,
					padSize: padSize
				)
			case .djx:
				Pad(
					trackName: "djx_wow",
					padText: "¡Wow!",
					padDevice: $selectedDevice,
					padVolume: 0.91,
					padSize: padSize
				)

				Pad(
					trackName: "djx_yeah_man",
					padText: "¡Yeah!",
					padDevice: $selectedDevice,
					padVolume: 0.95,
					padSize: padSize
				)
				
				Pad(
					trackName: "djx_ahh",
					padText: "¡Ahh! [1]",
					padDevice: $selectedDevice,
					padVolume: 0.95,
					padSize: padSize
				)
				
				Pad(
					trackName: "djx_go_1",
					padText: "¡Go! [1]",
					padDevice: $selectedDevice,
					padVolume: 0.95,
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
