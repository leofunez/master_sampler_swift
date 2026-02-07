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
		VStack(spacing: isTablet ? 10 : 3) {
			if isTablet {
				HStack (alignment: .top) {
					DevicesViewTablet(
						selectedDevice: $selectedDevice
					)

					Spacer()

					BanksView(
						selectedDevice: $selectedDevice,
						selectedSet: $selectedSet
					)
				}
				.frame(maxWidth: 900)
				.padding(.top, 20)

				PadsViewTablet(
					selectedDevice: $selectedDevice,
					selectedSet: $selectedSet
				)
				.frame(maxWidth: 900)
			} else {
				DevicesView(
					selectedDevice: $selectedDevice
				)

				PadsView(
					selectedDevice: $selectedDevice
				)
			}

			Spacer()
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.padding(.horizontal, isTablet ? 20 : 0)
		.background(
			AppColors.DARKEST
		)
		.onAppear {
			keepScreenOn(true)
		}
		.onDisappear {
			keepScreenOn(false)
		}
		// .edgesIgnoringSafeArea(.all)
		// .ignoresSafeArea()
	}
}
