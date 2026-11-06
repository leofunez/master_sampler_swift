//
//  DevicesView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 20/05/25.
//

import SwiftUI

struct DevicesView: View {
	@Binding var selectedDevice: DeviceModel
	
	@State private var buttonDeviceHeight: CGFloat = 0

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}
	var isiPhoneX: Bool {
		DeviceState.shared.isiPhoneX
	}

	init(
		selectedDevice: Binding<DeviceModel>
	) {
		_selectedDevice = selectedDevice
	}
	
	var body: some View {
		GeometryReader { geometry in
			let width = geometry.size.width
			//let buttonMobileWidth: CGFloat = (width - 40) / 5
			
			DevicesButtons(
				selectedDevice: $selectedDevice,
				buttonWidth: isiPad ? 110 : (isiPhoneX ? 52 : 56),
				buttonHeight: buttonDeviceHeight
			)
			.frame(width: width)
			.onAppear() {
				buttonDeviceHeight = isiPad ? 70 : 50
			}
		}
		.frame(maxWidth: .infinity, maxHeight: buttonDeviceHeight)
		.padding(.horizontal, 10)
	}
}
