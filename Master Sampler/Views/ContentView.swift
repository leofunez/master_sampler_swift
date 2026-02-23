//
//  ContentView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 24/04/25.
//

import SwiftUI
import UIKit

// Keep the screen ON during inactivity
func keepScreenOn(_ enabled: Bool) {
	print("Screen on: \(enabled)")
	UIApplication.shared.isIdleTimerDisabled = enabled
}

extension Collection {
	subscript(safe index: Index) -> Element? {
		indices.contains(index) ? self[index] : nil
	}
}

struct ContentView: View {
	@State private var selectedDevice: DeviceModel = .dv14
	@State private var selectedSet: String = "Set 1"

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	var body: some View {
		VStack(spacing: isTablet ? 10 : 5) {
			DevicesView(
				selectedDevice: $selectedDevice
			)
			.frame(maxWidth: isTablet ? (180 * 4) : .infinity)

			PadsView(
				selectedDevice: $selectedDevice
			)
			.frame(maxWidth: isTablet ? (180 * 4) : .infinity)
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.padding(.horizontal, isTablet ? 20 : 0)
		.defersSystemGestures(on: .bottom)
		.background(
			AppColors.DARKEST
		)
		.onAppear {
			keepScreenOn(true)
		}
		.onDisappear {
			keepScreenOn(false)
		}
	}
}
