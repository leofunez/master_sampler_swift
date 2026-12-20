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

	/// Clear all MIDI bindings.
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
