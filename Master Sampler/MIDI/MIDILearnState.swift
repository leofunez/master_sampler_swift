//
//	MIDILearnState.swift
//	Master Sampler
//
//	Created by Leonardo Funez on 15/12/26.
//

import Foundation

/// Shared observable holding which MIDI-mapping control is currently in
/// "learn" mode, awaiting the next incoming MIDI note.
///
/// The learn state used to live as `@State` inside each `MidiMap*` view,
/// but the global `MIDIManager.shared.onMIDIMessage` handler (installed by
/// `SettingsMIDIView`) needs to read and clear it from outside the view
/// hierarchy — SwiftUI views have no `.shared` singleton to reach into.
/// Keeping it here lets the views observe it via `@ObservedObject` and the
/// message handler mutate it directly.
///
/// Only one target can be pending at a time: each `beginLearning*` clears
/// the others, so a captured note is always bound unambiguously. The target
/// itself (device / bank letter / pad position) is stored rather than a
/// view-local index, so the handler never needs the views' private arrays.
final class MIDILearnState: ObservableObject {
	static let shared = MIDILearnState()

	/// Device awaiting a learn note, if any.
	@Published var pendingDevice: DeviceModel? = nil

	/// Bank letter awaiting a learn note, if any.
	@Published var pendingBank: String? = nil

	/// 1-based pad position awaiting a learn note, if any.
	@Published var pendingPadPosition: Int? = nil

	/// Whether the repeat toggle is awaiting a learn note.
	@Published var isLearningRepeat = false

	/// Whether the repeat level is awaiting a learn note. Independent of
	/// `isLearningRepeat` — Loop Level binds separately from Loop Pad.
	@Published var pendingLevel = false

	/// Whether master volume is awaiting a learn note.
	@Published var pendingVolume = false

	private init() {}

	/// Whether any control is currently awaiting a learn note.
	var hasPendingTarget: Bool {
		pendingDevice != nil || pendingBank != nil || pendingPadPosition != nil || isLearningRepeat || pendingLevel || pendingVolume
	}

	/// Start learning for a device, cancelling any other pending target.
	func beginLearningDevice(_ device: DeviceModel) {
		clearAllPending()
		pendingDevice = device
	}

	/// Start learning for a bank, cancelling any other pending target.
	func beginLearningBank(_ bank: String) {
		clearAllPending()
		pendingBank = bank
	}

	/// Start learning for a pad position, cancelling any other pending target.
	func beginLearningPad(position: Int) {
		clearAllPending()
		pendingPadPosition = position
	}

	/// Toggle learning for the repeat binding.
	func toggleRepeatLearning() {
		let next = !isLearningRepeat
		clearAllPending()
		isLearningRepeat = next
	}

	/// Toggle learning for the repeat level binding.
	func toggleLevelLearning() {
		let next = !pendingLevel
		clearAllPending()
		pendingLevel = next
	}

	/// Toggle learning for the master volume binding.
	func toggleVolumeLearning() {
		let next = !pendingVolume
		clearAllPending()
		pendingVolume = next
	}

	/// Cancel all pending learn targets.
	func clearAllPending() {
		pendingDevice = nil
		pendingBank = nil
		pendingPadPosition = nil
		isLearningRepeat = false
		pendingLevel = false
		pendingVolume = false
	}
}
