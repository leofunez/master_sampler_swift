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

	/// Mark a pad as pressed via MIDI, then auto-release after ~150ms.
	/// Safe to call from any thread (marshals to main via @MainActor behavior
	// of @Published).
	func press(_ padIndex: String) {
		pressedPadIndex = padIndex
		DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
			guard self?.pressedPadIndex == padIndex else { return }
			self?.pressedPadIndex = nil
		}
	}
}
