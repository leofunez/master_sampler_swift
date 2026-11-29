//
//  Pad.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 7/04/25.
//

import AudioKit
import SwiftUI

struct Pad: View {
	var trackName: String
	var padText: String
	var padIndex: String
	var padSize: CGFloat

	@Binding var padDevice: DeviceModel
	@Binding var padVolume: Float

	@State private var isPressed: Bool = false
	@State private var volume: Float = 5.0

	@State private var activePlayer: AudioKitPlayer?

	// GLISS
	// Optional touch hooks forwarded to instantTouch. Used by MakerView's
	// gliss: onTouchBegan records which pad the touch started on, onGlissEnded
	// clears the gliss state when this pad's finger lifts, onMoved reports
	// every movement with the location inside this pad.
	var onTouchBegan: (() -> Void)? = nil
	var onGlissEnded: (() -> Void)? = nil
	var onMoved: ((CGPoint) -> Void)? = nil

	init(
		trackName: String,
		padText: String,
		padIndex: String,
		padDevice: Binding<DeviceModel>,
		padVolume: Binding<Float>,
		padSize: CGFloat = 100,
		// Gliss
		onTouchBegan: (() -> Void)? = nil,
		onGlissEnded: (() -> Void)? = nil,
		onMoved: ((CGPoint) -> Void)? = nil
	) {
		self.trackName = trackName
		self.padText = padText
		self.padIndex = padIndex
		self._padDevice = padDevice
		self._padVolume = padVolume
		self.padSize = padSize
		// Gliss
		self.onTouchBegan = onTouchBegan
		self.onGlissEnded = onGlissEnded
		self.onMoved = onMoved
	}

	var body: some View {
		// Gliss is opt-in: only MakerView's sound pads pass the touch hooks.
		// Pads without them (main grids, counters, rows) never attach the
		// TouchTrack recognizer and keep the original tap/repeat behavior.
		let glissEnabled = onTouchBegan != nil || onGlissEnded != nil || onMoved != nil

		return PadButton(
			padSize: padSize,
			padText: padText,
			padIndex: padIndex,
			isPressed: $isPressed,
			padDevice: padDevice
		)
		.id("\(padDevice)-\(trackName)-\(padVolume)")
		.frame(width: padSize, height: padSize)
		// instantTouch fires at touchesBegan — same timing as a Timer callback,
		// before SwiftUI's gesture disambiguation pipeline runs.
		// This is why repeat feels instant: it uses a Timer. Now single taps do too.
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
				// Register as held so a gliss from another finger can't
				// re-trigger this pad while it's down (it already sounded
				// once — or is looping, in repeat mode — until released).
				if glissEnabled {
					HeldPadsState.shared.markHeld(padIndex)
				}
			},
			// Fires on .ended/.cancelled/.failed — the proven recognizer's
			// guaranteed cleanup: stop repeat and release the pressed state
			// even if the touch tracker never delivered its end event, so a
			// pad can never stay dead. Idempotent with onTouchEnded below.
			onEnded: {
				activePlayer?.stopNoteRepeat()
				activePlayer = nil
				if isPressed {
					isPressed = false
					if glissEnabled {
						HeldPadsState.shared.markReleased(padIndex)
					}
				}
			},
			// Gliss — onTouchEnded only exists on gliss-enabled pads; it
			// fires when the finger actually lifts (.ended) or the touch is
			// taken away (.cancelled), whichever path gets there first.
			onTouchBegan: onTouchBegan,
			onTouchEnded: glissEnabled ? {
				isPressed = false
				HeldPadsState.shared.markReleased(padIndex)
				onGlissEnded?()
			} : nil,
			onMoved: onMoved
		)
		.onAppear() {
			AudioKitPlayerPool.shared.prewarm(tracks: [
				(name: trackName, volume: Float(padVolume))
			])
		}
		.onDisappear() {
			activePlayer?.stopNoteRepeat()
			activePlayer = nil
			// The cell is going away (set/bank switch, grid rebuild) while
			// possibly held — release everything so no state leaks into the
			// next layout.
			if isPressed {
				isPressed = false
				if glissEnabled {
					HeldPadsState.shared.markReleased(padIndex)
				}
			}
			onGlissEnded?()
		}
	}
}
