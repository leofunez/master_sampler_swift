//
//  BanksView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/06/25.
//

import SwiftUI

struct BanksView: View {
	@Binding var selectedDevice: DeviceModel
	@Binding var selectedSet: String

	@State private var setListButtons: [String] = []

	func setSetListButtons(device: DeviceModel = .dv14) {
		// Reset to Set 1
		selectedSet = "Set 1"
		
		// Update SET button list and the sounds filename by selected device
		switch device {
		case .dv14:
			setListButtons = ["Set 1", "Set 2", "Set 3", "Set 4", "Set 5"]
		case .dv5:
			setListButtons = ["Set 1", "Set 2", "Set 3", "Set 4", "Set 5"]
		case .dv55:
			setListButtons = ["Set 1", "Set 2", "Set 3", "Set 4", "Set 5"]
		case .dvj:
			setListButtons = ["Set 1", "Set 2", "Set 3", "Set 4", "Set 5"]
		default:
			setListButtons = []
		}
	}

	var body: some View {
		HStack {
			BanksButtons(
				options: setListButtons,
				selectedDevice: $selectedDevice,
				selectedOption: $selectedSet
			)
		}
		.padding(.horizontal, 10)
		.onAppear() {
			setSetListButtons()
		}
		.onChange(of: selectedDevice) { _ in
			setSetListButtons()
		}
	}
}
