//
//  DevicesViewTablet.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/06/25.
//

import SwiftUI

struct DevicesViewTablet: View {
	@Binding var selectedDevice: DeviceModel
	
	@State private var buttonDeviceHeight: CGFloat = 0
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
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
							buttonWidth: isTablet ? 70 : mobileButtonWidth,
							buttonHeight: isTablet ? 50 : buttonDeviceHeight
						)
					}
					.onAppear() {
						buttonDeviceHeight = mobileButtonWidth / 1.7
					}
				}
				.frame(maxWidth: .infinity, maxHeight: isTablet ? 50 : buttonDeviceHeight)
				// .Devices
			}
		}
		.frame(maxWidth: 380)
		.padding(.horizontal, 10)
	}
}
