//
//  PadMaker.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 22/08/26.
//

import AudioKit
import SwiftUI

struct PadMaker: View {
	var trackName: String
	var padText: String
	var padIndex: String
	var padDevice: DeviceModel = .dv14
	var padVolume: Float // Volume from .json file
	var padSize: CGFloat
	
	@State private var activePlayer: AudioKitPlayer?
	
	@State private var isPressed: Bool = false
	@State private var volume: Float = 1.0
	
	init(
		trackName: String,
		padText: String,
		padIndex: String,
		padDevice: DeviceModel,
		padVolume: Float,
		padSize: CGFloat = 100,
	) {
		self.trackName = trackName
		self.padText = padText
		self.padIndex = padIndex
		self.padDevice = padDevice
		self.padVolume = padVolume
		self.padSize = padSize
		
		// Init Player
		//volume = Float(padVolume)
		let computedVolume = Float(padVolume)
		self._volume = State(initialValue: computedVolume)
	}
	
	func resetPad() {
		volume = padVolume
	}
	
	var body: some View {
		PadButton(
			padSize: padSize,
			padText: padText,
			padIndex: padIndex,
			showDeviceName: true,
			isPressed: $isPressed,
			padDevice: padDevice
		)
		.id("\(padDevice)-\(trackName)")
		.instantTouch(
			onBegan: {
				guard !isPressed else { return }
				let player = AudioKitPlayerPool.shared.player(
					for: trackName,
					volume: Float(padVolume)
				)
				activePlayer = player
				if RepeatState.shared.isRepeating {
					player.startNoteRepeat()
				} else {
					player.play()
				}
				isPressed = true
			},
			onEnded: {
				isPressed = false
				activePlayer?.stopNoteRepeat()
				activePlayer = nil
			}
		)
		.onChange(of: padDevice) { _ in
			resetPad()
		}
		.onAppear() {
			volume = Float(padVolume)
			AudioKitPlayerPool.shared.prewarm(tracks: [
				(name: trackName, volume: Float(padVolume))
			])
		}
		.onDisappear() {
			activePlayer?.stopNoteRepeat()
			activePlayer = nil
		}
	}
}
