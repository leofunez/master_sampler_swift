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
				// Two-layer guard against double-sound:
				// 1. isPressed — blocks a second .began for the SAME touch.
				// 2. HeldPadsState — global, view-identity-independent.
				//    Blocks a replay even when isPressed was reset by a
				//    spurious UILongPress .cancelled while the finger is
				//    still down (the remaining PadGrid double-sound case).
				guard !isPressed else { return }
				guard !HeldPadsState.shared.isHeld(padIndex) else { return }

				NSLog("🔴 onBegan pad=%@ track=%@", padIndex, trackName)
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
				HeldPadsState.shared.markHeld(padIndex)
			},
			// Fires on .ended/.cancelled/.failed — guaranteed repeat cleanup
			// for the proven recognizer. Deliberately does NOT touch isPressed
			// or HeldPadsState: a spurious .cancelled (finger NOT actually
			// lifted) must not darken the pad's LED or release the held state
			// — otherwise a multi-pad combo looks like a pad "wasn't pressed"
			// while its sound plays. isPressed is cleared ONLY by
			// onTouchEnded (true finger lift / system cancel) and onDisappear
			// (grid rebuild), both guaranteed for the tracked touch.
			onEnded: {
				activePlayer?.stopNoteRepeat()
				activePlayer = nil
			},
			// Fires when the touch truly terminates (.ended finger lift, or
			// .cancelled by the system) — the single, authoritative release
			// point for HeldPadsState.
			onTouchBegan: onTouchBegan,
			onTouchEnded: {
				NSLog("⚪️ onTouchEnded pad=%@", padIndex)
				isPressed = false
				HeldPadsState.shared.markReleased(padIndex)
				onGlissEnded?()
			},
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
			isPressed = false
			HeldPadsState.shared.markReleased(padIndex)
			onGlissEnded?()
		}
	}
}
