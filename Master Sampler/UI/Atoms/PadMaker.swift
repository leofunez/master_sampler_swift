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
	var padVolume: Float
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
		
		let computedVolume = Float(padVolume)
		self._volume = State(initialValue: computedVolume)
	}
	
	func resetPad() {
		volume = padVolume
	}
	
	var body: some View {
		Pad(
			trackName: trackName,
			padText: padText,
			padIndex: padIndex,
			padDevice: .constant(padDevice),
			padVolume: .constant(padVolume),
			padSize: padSize
		)
		.onDisappear() {
			activePlayer?.stopNoteRepeat()
			activePlayer = nil
		}
	}
}
