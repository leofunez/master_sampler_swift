//
//  ContentView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 24/04/25.
//

import SwiftUI

extension Collection {
	subscript(safe index: Index) -> Element? {
		indices.contains(index) ? self[index] : nil
	}
}

struct ContentView: View {
	@State private var selectedDevice: DeviceModel = .dd14
	@State private var selectedSet: String = "Set 1"
	@State private var lastActivityTime = Date()
	@State private var silentPlayer: Player?
	
	// Timer to check for inactivity
	let inactivityTimer = Timer.publish(every: 3, on: .main, in: .common).autoconnect()
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	// Function to play silent track
	private func playSilentTrack() {
		if Date().timeIntervalSince(lastActivityTime) >= 0 {
			if silentPlayer == nil {
				silentPlayer = Player(trackName: "dd14_kick_1", volume: 0)
			}
			silentPlayer?.play()
		}
	}

	init() {
		lastActivityTime = Date()
	}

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
		.onAppear() {
			playSilentTrack()
		}
		.onReceive(inactivityTimer) { _ in
			playSilentTrack()
		}
		.onTapGesture {
			lastActivityTime = Date()
		}
		// .edgesIgnoringSafeArea(.all)
		// .ignoresSafeArea()
	}
}
