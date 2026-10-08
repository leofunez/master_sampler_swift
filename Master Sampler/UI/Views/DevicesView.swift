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
		GeometryReader { geometry in
			let width = geometry.size.width
			//let buttonMobileWidth: CGFloat = (width - 40) / 5
			
			DevicesButtons(
				selectedDevice: $selectedDevice,
				buttonWidth: isTablet ? 110 : 56,
				buttonHeight: buttonDeviceHeight
			)
			.frame(width: width)
			.onAppear() {
				buttonDeviceHeight = isTablet ? 70 : 50
			}
		}
		.frame(maxWidth: .infinity, maxHeight: buttonDeviceHeight)
		.padding(.horizontal, 10)
	}
}
