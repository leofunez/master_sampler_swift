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

	// App background pattern overlay (independent layer), persisted via BackgroundPatternEnt.
	@ObservedObject private var backgroundPatternState = BackgroundPatternState.shared


	// Keeps the audio engine alive when connected via USB-C — without this,
	// iOS drops the audio session after ~3s of silence.
	// The player is built ONCE in startKeepAlive() so reload() (file read +
	// sampler prime) never runs on the main thread during an active session.
	private func buildKeepAlivePlayerIfNeeded() {
		guard keepAlivePlayer == nil else { return }
		let player = AudioKitPlayer()
		player.reload(
			trackName: "dv14_hihat_closed_3",
			volume: 0.06,
			masterVolume: AudioKitPlayerPool.shared.globalVolume
		)
		keepAlivePlayer = player
	}

	private func playKeepAliveTick() {
		guard let player = keepAlivePlayer else { return }
		player.play()
		// Stop after the sound has rung so voices don't stack over long sessions.
		DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
			player.stopNote()
		}
	}

	private func startKeepAlive() {
		stopKeepAlive()
		buildKeepAlivePlayerIfNeeded()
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

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	var body: some View {
		VStack(spacing: 6) {
			DevicesView(
				selectedDevice: $selectedDevice
			)
			.frame(maxWidth: isiPad ? (180 * 4) : .infinity)

			PadsView(
				selectedDevice: $selectedDevice
			)
			.frame(maxWidth: isiPad ? (180 * 4) : .infinity)
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.padding(.horizontal, isiPad ? 20 : 0)
		.defersSystemGestures(on: .bottom)
		.background {
			ZStack {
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

				// Pattern overlay: independent layer tiled (CSS
				// background-repeat style) over wallpaper/solid/neon.
				// ImagePaint repeats the asset at its natural size.
				if let pattern = backgroundPatternState.patternName {
					Rectangle()
						.fill(
							ImagePaint(image: Image(pattern))
						)
						.ignoresSafeArea()
						.allowsHitTesting(false)
				}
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
			BackgroundPatternState.shared.loadFromStore()
			// .Load GlobalStates

			/// MIDI
			// Initialize CoreMIDI for controller support
			MIDIManager.shared.start()
			MIDIManager.shared.refreshSources()

			// Route incoming MIDI notes to the mapper so controller keys
			// trigger pads regardless of whether SettingsMIDIView was visited.
			MIDIManager.shared.onMIDIMessage = { status, note, velocity in
				MIDIMapper.shared.handle(status: status, note: note, velocity: velocity)
			}
			/// .MIDI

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
				// Cancel any in-flight MIDI learn — the settings screen
				// that would capture the note is no longer visible.
				MIDILearnState.shared.clearAllPending()

				AudioKitPlayerPool.shared.stopAllNoteRepeats()
			} else if phase == .active {
				startKeepAlive()
				
				/// MIDI
				// Re-scan for MIDI devices that may have connected while
				// the app was in the background.
				MIDIManager.shared.refreshSources()
				/// .MIDI
			}
		}
	}
}
