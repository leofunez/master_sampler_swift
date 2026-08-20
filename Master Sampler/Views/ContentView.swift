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

	@State private var keepAliveTimer: Timer?

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	// It looks like the audio, after 3 seconds with no press, turns down.
	// This function is to avoid the audio drops when the device is connected via USB-C.
	private func playKeepAliveTick() {
		let player = AudioKitPlayerPool.shared.player(
			for: "dv14_hihat_closed_3",
			volume: 0.06
		)

		player.play()
	}

	private func startKeepAlive() {
		keepAliveTimer?.invalidate()

		playKeepAliveTick()

		let timer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { _ in
			playKeepAliveTick()
		}
		RunLoop.current.add(timer, forMode: .common)
		keepAliveTimer = timer
	}

	private func stopKeepAlive() {
		keepAliveTimer?.invalidate()
		keepAliveTimer = nil
	}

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
			startKeepAlive()
		}
		.onDisappear {
			keepScreenOn(false)
			stopKeepAlive()
		}
	}
}
