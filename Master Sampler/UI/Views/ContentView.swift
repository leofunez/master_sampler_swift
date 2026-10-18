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
	@State private var keepAlivePlayer: AudioKitPlayer?
	@Environment(\.scenePhase) private var scenePhase

	// App background (Dark / White / Gray), persisted via BackgroundEnt.
	@ObservedObject private var backgroundState = BackgroundColorState.shared

	// App background image, persisted via BackgroundImageEnt.
	@ObservedObject private var backgroundImageState = BackgroundImageState.shared

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	// It looks like the audio, after 3 seconds with no press, turns down.
	// This function is to avoid the audio drops when the device is connected via USB-C.
	// Uses a dedicated (non-pooled) player so the 1.5s tick never pollutes
	// the shared pool LRU or fights user pads for voices.
	private func playKeepAliveTick() {
		if keepAlivePlayer == nil {
			let player = AudioKitPlayer()

			player.reload(
				trackName: "dv14_hihat_closed_3",
				volume: 0.06,
				masterVolume: AudioKitPlayerPool.shared.globalVolume
			)

			keepAlivePlayer = player
		} else {
			keepAlivePlayer?.baseVolume = 0.06
			keepAlivePlayer?.applyMaster(AudioKitPlayerPool.shared.globalVolume)
		}

		guard let player = keepAlivePlayer else { return }

		player.play()

		// Release the one-shot voice after it has sounded so repeated
		// ticks can't stack hanging sampler voices over a long session.
		let tickPlayer = player

		DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
			tickPlayer.stopNote()
		}
	}

	private func startKeepAlive() {
		stopKeepAlive()

		playKeepAliveTick()

		let timer = Timer(timeInterval: 1.5, repeats: true) { _ in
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
		VStack(spacing: 6) {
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
		.background {
			if let wallpaper = backgroundImageState.imageName {
				GeometryReader { geo in
					let fullWidth = geo.size.width
						+ geo.safeAreaInsets.leading + geo.safeAreaInsets.trailing
					let fullHeight = geo.size.height
						+ geo.safeAreaInsets.top + geo.safeAreaInsets.bottom

					Image(wallpaper)
						.resizable()
						.scaledToFill()
						.frame(width: fullWidth, height: fullHeight)
						.clipped()
						.offset(x: -geo.safeAreaInsets.leading,
							y: -geo.safeAreaInsets.top)
				}
			} else {
				Rectangle()
					.fill(resolveBackgroundColor(backgroundState.background))
					.ignoresSafeArea()
			}
		}
		.onAppear {
			keepScreenOn(true)
			
			// Load GlobalStates
			VolumeState.shared.loadFromStore()
			RepeatState.shared.loadFromStore()
			PadThemeState.shared.loadFromStore()
			PadColorStyleState.shared.loadFromStore()
			BackgroundColorState.shared.loadFromStore()
			BackgroundImageState.shared.loadFromStore()
			// .Load GlobalStates

			startKeepAlive()
		}
		.onDisappear {
			keepScreenOn(false)

			stopKeepAlive()

			AudioKitPlayerPool.shared.stopAllNoteRepeats()
		}
		.onChange(of: scenePhase) { phase in
			if phase == .background {
				stopKeepAlive()
				AudioKitPlayerPool.shared.stopAllNoteRepeats()
			} else if phase == .active {
				startKeepAlive()
			}
		}
	}
}
