//
//  MIDIPadPressState.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 22/08/26.
//

import Foundation

/// Shared observable that reflects which grid pad is currently "pressed" via MIDI.
///
/// Used by `Pad` to render the same visual feedback as a finger tap when a
/// MIDI note triggers a pad. The pressed state auto-clears after a short
/// delay (~150ms) to mimic a quick finger press/release cycle.
final class MIDIPadPressState: ObservableObject {
	static let shared = MIDIPadPressState()

	/// The padIndex currently pressed via MIDI, or nil if none.
	@Published private(set) var pressedPadIndex: String? = nil

	private init() {}

	/// Mark a pad as pressed via MIDI. Stays pressed until `release(_:)`
	/// is called (typically on MIDI Note Off) so a held key keeps the pad
	/// lit like a held finger tap.
	/// Safe to call from any thread (marshals to main via @MainActor behavior
	// of @Published).
	func press(_ padIndex: String) {
		pressedPadIndex = padIndex
	}

	/// Release the pressed pad visual state, but only if `padIndex` matches
	/// the currently pressed pad. Safe to call from any thread.
	func release(_ padIndex: String) {
		guard pressedPadIndex == padIndex else { return }
		pressedPadIndex = nil
	}
}
