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
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	init(
		selectedDevice: Binding<DeviceModel>
	) {
		_selectedDevice = selectedDevice
	}
	
	var body: some View {
		HStack(alignment: .top, spacing: 0) {
			// Devices
			VStack(alignment: .center, spacing: isTablet ? 10 : 0) {
				BlockTitle(text: "Maker / Preset Devices")
				
				GeometryReader { geometry in
					let width = geometry.size.width
					let buttonMobileWidth: CGFloat = (width - 40) / 5
					
					HStack(spacing: 5) {
						DevicesButtons(
							selectedDevice: $selectedDevice,
							buttonWidth: isTablet ? 110 : buttonMobileWidth,
							buttonHeight: buttonDeviceHeight
						)
					}
					.onAppear() {
						buttonDeviceHeight = isTablet ? 70 : 50
					}
				}
				.frame(maxWidth: .infinity, maxHeight: buttonDeviceHeight)
			}
			.frame(height: buttonDeviceHeight)
			.padding(.leading, 10)
			// .Devices
			
			Spacer()
			
			// Settings
			SettingsButton()
			.padding(.trailing, 10)
			// .Settings
		}
	}
}
