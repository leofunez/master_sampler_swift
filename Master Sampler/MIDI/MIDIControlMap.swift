//
//  MIDIControlMap.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 7/12/26.
//

import Foundation

/// A single MIDI → app action binding.
struct MIDIBinding: Codable, Hashable {
	let midiNote: UInt8        // Controller note number (e.g. 36, 38, 42...)
	let action: MIDIAction     // What it triggers in the app
}

enum MIDIAction: Codable, Hashable {
	case playPad(position: Int)   // 1-based grid position — follows bank/device changes
	case toggleRepeat                   // Start/stop note repeat
	case masterVolume(delta: Float)     // CC-style volume nudge (future)
	case nextDevice                     // Switch to next device (future)
	case previousDevice                 // Switch to previous device (future)
	case nextSet                        // Switch to next bank/set (future)
	case previousSet                    // Switch to previous bank/set (future)
	case makerEdit                      // Toggle maker edit mode (future)
	case switchDevice(device: DeviceModel)   // Switch to specific device
	case switchBank(bank: String)            // Switch to specific bank/set
	case cycleRepeatLevel                    // Cycle repeat level (0→1→2…→10→0)
	case cycleVolumeLevel                    // Cycle master volume (1→2…→11→1)
}

/// Physical controller pad → app grid position mapping (from reference images).
/// Pattern: top-to-bottom, left-to-right row order.
/// PAD13 (top-left) → Position 1, PAD04 (bottom-right) → Position 16.
enum MIDIPadPositionMap {
	/// physical PAD number → app grid position (1-16)
	static let padToPosition: [Int: Int] = [
		13: 1, 14: 2, 15: 3, 16: 4,
		9:  5,  10: 6, 11: 7, 12: 8,
		5:  9,  6: 10, 7: 11, 8: 12,
		1:  13, 2: 14, 3: 15, 4: 16,
	]

	/// app grid position → physical PAD number (reverse lookup)
	static let positionToPad: [Int: Int] = {
		var dict: [Int: Int] = [:]
		for (pad, position) in padToPosition {
			dict[position] = pad
		}
		return dict
	}()
}

/// Default MIDI note numbers for each controller's physical pads.
/// These are starting points; the user can override via Learn mode.
enum MIDIDefaultNoteMap {
	/// AKAI MPD218: pads typically send notes 36-51 (channel 10)
	static let mpd218: [Int: UInt8] = [
		1: 49, 2: 50, 3: 51, 4: 52,   // bottom row PAD1-4 → notes 49-52
		5: 45, 6: 46, 7: 47, 8: 48,   // row 3 PAD5-8 → notes 45-48
		9: 41, 10: 42, 11: 43, 12: 44, // row 2 PAD9-12 → notes 41-44
		13: 36, 14: 37, 15: 38, 16: 39, // top row PAD13-16 → notes 36-39
	]

	/// M-VAVE SMC-PAD: pads typically send notes starting from 36
	static let smcPad: [Int: UInt8] = [
		1: 36, 2: 37, 3: 38, 4: 39,
		5: 40, 6: 41, 7: 42, 8: 43,
		9: 44, 10: 45, 11: 46, 12: 47,
		13: 48, 14: 49, 15: 50, 16: 51,
	]

	/// JAMJUM JP-1: default assumption (sequential from 36)
	static let jamjum: [Int: UInt8] = [
		1: 36, 2: 37, 3: 38, 4: 39,
		5: 40, 6: 41, 7: 42, 8: 43,
		9: 44, 10: 45, 11: 46, 12: 47,
		13: 48, 14: 49, 15: 50, 16: 51,
	]
}

/// Persistable, user-editable mapping table. Stored in UserDefaults.
final class MIDIControlMap: ObservableObject {
	static let shared = MIDIControlMap()

	@Published var bindings: [MIDIBinding] = []

	/// Transient MIDI note captured during learn mode, awaiting a target pad.
	@Published var learnPendingNote: UInt8? = nil

	private let defaultsKey = "MIDIControlMap.bindings"

	private init() { load() }

	/// Returns the binding for a given MIDI note, if any.
	func binding(for midiNote: UInt8) -> MIDIBinding? {
		bindings.first { $0.midiNote == midiNote }
	}

	/// Adds or replaces a binding for a MIDI note.
	func set(_ binding: MIDIBinding) {
		bindings.removeAll { $0.midiNote == binding.midiNote }
		bindings.append(binding)
		save()
	}

	/// Removes the binding for a MIDI note.
	func remove(for midiNote: UInt8) {
		bindings.removeAll { $0.midiNote == midiNote }
		save()
	}

	/// Removes the binding for a given grid position (pad).
	func removeBinding(for position: Int) {
		bindings.removeAll { binding in
			if case .playPad(let pos) = binding.action {
				return pos == position
			}
			return false
		}
		save()
		print("🎹 MIDI: removed binding for Position \(position)")
	}

	/// Removes all device-switching bindings (.switchDevice).
	func removeDeviceBindings() {
		bindings.removeAll { binding in
			if case .switchDevice = binding.action {
				return true
			}
			return false
		}
		save()
		print("🎹 MIDI: cleared all device bindings")
	}

	/// Removes all bank-switching bindings (.switchBank).
	func removeBankBindings() {
		bindings.removeAll { binding in
			if case .switchBank = binding.action {
				return true
			}
			return false
		}
		save()
		print("🎹 MIDI: cleared all bank bindings")
	}

	/// Removes all pad bindings (.playPad).
	func removePadBindings() {
		bindings.removeAll { binding in
			if case .playPad = binding.action {
				return true
			}
			return false
		}
		save()
		print("🎹 MIDI: cleared all pad bindings")
	}

	/// Removes all repeat-level bindings (.cycleRepeatLevel).
	func removeRepeatLevelBindings() {
		bindings.removeAll { binding in
			if case .cycleRepeatLevel = binding.action {
				return true
			}
			return false
		}
		save()
		print("🎹 MIDI: cleared all repeat level bindings")
	}

	/// Removes all master-volume bindings (.cycleVolumeLevel).
	func removeVolumeLevelBindings() {
		bindings.removeAll { binding in
			if case .cycleVolumeLevel = binding.action {
				return true
			}
			return false
		}
		save()
		print("🎹 MIDI: cleared all volume level bindings")
	}

	/// Removes all toggle-repeat bindings (.toggleRepeat).
	func removeRepeatBindings() {
		bindings.removeAll { binding in
			if case .toggleRepeat = binding.action {
				return true
			}
			return false
		}
		save()
		print("🎹 MIDI: cleared all repeat bindings")
	}

/// Removes the device-switching binding for a specific device.
func removeDeviceBinding(device: DeviceModel) {
	bindings.removeAll { binding in
		if case .switchDevice(let dev) = binding.action {
			return dev == device
		}
		return false
	}
	save()
	print("🎹 MIDI: removed device binding for \(device.rawValue)")
}

/// Removes the bank-switching binding for a specific bank letter.
func removeBankBinding(bank: String) {
	bindings.removeAll { binding in
		if case .switchBank(let b) = binding.action {
			return b == bank
		}
		return false
	}
	save()
	print("🎹 MIDI: removed bank binding for \(bank)")
}

/// Removes the pad-binding for a specific position.
func removePadBinding(position: Int) {
	bindings.removeAll { binding in
		if case .playPad(let pos) = binding.action {
			return pos == position
		}
		return false
	}
	save()
	print("🎹 MIDI: removed pad binding for position \(position)")
}

/// Returns all bindings sorted by MIDI note for display.
var sortedBindings: [MIDIBinding] {
	bindings.sorted { $0.midiNote < $1.midiNote }
}

	/// Auto-bind all 16 controller pads to app grid positions using the
	/// default note map for the given controller. Overwrites any existing
	/// bindings for those notes.
	func autoBind(controller: String, noteMap: [Int: UInt8]) {
		var newBindings: [MIDIBinding] = []

		for (padNumber, midiNote) in noteMap {
			guard let position = MIDIPadPositionMap.padToPosition[padNumber] else { continue }
			newBindings.append(MIDIBinding(
				midiNote: midiNote,
				action: .playPad(position: position)
			))
		}

		// Keep existing bindings that are NOT being auto-bound (user overrides)
		let autoBoundNotes = Set(noteMap.values)
		let existing = bindings.filter { !autoBoundNotes.contains($0.midiNote) }
		bindings = existing + newBindings

		save()
		print("🎹 MIDI: auto-bound \(newBindings.count) pads for \(controller)")
	}

	/// Clear all auto-bound bindings, keeping only user-learned ones.
	/// Not currently used — auto-bind merges with existing.
	func clearAll() {
		bindings.removeAll()
		save()
	}

	// MARK: - Private

	private func load() {
		guard let data = UserDefaults.standard.data(forKey: defaultsKey),
			  let decoded = try? JSONDecoder().decode([MIDIBinding].self, from: data) else { return }
		bindings = decoded
	}

	private func save() {
		if let data = try? JSONEncoder().encode(bindings) {
			UserDefaults.standard.set(data, forKey: defaultsKey)
		}
	}
}
