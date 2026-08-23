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
		VStack(alignment: .center, spacing: isTablet ? 10 : 0) {
			// Devices
			BlockTitle(text: "Preset Devices / Maker")
			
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
			// .Devices
		}
		.frame(height: buttonDeviceHeight)
		.padding(.horizontal, 10)
		//.background(.red)
	}
}
