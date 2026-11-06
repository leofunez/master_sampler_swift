//
//  DevicesTabletView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 22/08/26.
//

import SwiftUI

struct DevicesTabletView: View {
	@Binding var selectedDevice: DeviceModel
	
	@State private var buttonDeviceHeight: CGFloat = 0
	
	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	init(
		selectedDevice: Binding<DeviceModel>
	) {
		_selectedDevice = selectedDevice
	}
	
	var body: some View {
		HStack {
			VStack(alignment: .trailing, spacing: 5) {
				// Devices
				BlockTitle(text: "Device Presets / Maker")
					.frame(width: 380)
				
				GeometryReader { geometry in
					let width = geometry.size.width
					let mobileButtonWidth: CGFloat = (width - 40) / 5
					
					HStack(spacing: 5) {
						DevicesButtons(
							selectedDevice: $selectedDevice,
							buttonWidth: isiPad ? 70 : mobileButtonWidth,
							buttonHeight: isiPad ? 50 : buttonDeviceHeight
						)
					}
					.onAppear() {
						buttonDeviceHeight = mobileButtonWidth / 1.7
					}
				}
				.frame(maxWidth: .infinity, maxHeight: isiPad ? 50 : buttonDeviceHeight)
				// .Devices
			}
		}
		.frame(maxWidth: 380)
		.padding(.horizontal, 10)
	}
}
