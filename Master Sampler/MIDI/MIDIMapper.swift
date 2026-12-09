//
//  MIDIMapper.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 7/12/26.
//

import Foundation
import AudioKit

/// Maps incoming MIDI messages to app actions:
/// - Note On → play sound at bound grid position (resolved dynamically per bank/device)
/// - Note Off → stop note repeat
/// - Control Change → reserved for future volume / parameter mapping
///
/// The track name for each grid position is resolved through `trackNameForPosition`,
/// which PadsView and MakerView set whenever the active device/set changes. This way
/// a single MIDI binding (e.g. note 36 → position 1) automatically follows bank
/// switches — no re-setup required.
///
/// All calls must be made on the main queue (MIDIManager already guarantees
/// this). The audio path reuses the prewarmed AudioKitPlayerPool so play()
/// is O(1) — no file I/O, no allocation — keeping latency minimal.
final class MIDIMapper {
	static let shared = MIDIMapper()

	/// Resolves a 1-based grid position to the current sound's track name.
	/// PadsView and MakerView set this whenever their active device/set changes.
	/// Return nil for empty/out-of-range positions.
	var trackNameForPosition: ((Int) -> String?)? = nil

	/// Maximum number of grid positions available for auto-binding.
	/// iPad layout has 20 positions (12 Dynamics + 4 Base + 4 Aux).
	/// iPhone layout has 16 positions (8 Dynamics + 4 Base + 4 Aux).
	/// Defaults to 16 for controllers with 16 pads (MPX 16, M-VAVE, JAMJUM, etc.).
	var maxPositions: Int = 16

	private init() {}

	/// Entry point from MIDIManager's onMIDIMessage callback.
	func handle(status: UInt8, note: UInt8, velocity: UInt8) {
		let command = status & 0xF0

		switch command {
		case 0x90: // Note On
			if velocity > 0 {
				handleNoteOn(note: note, velocity: velocity)
			} else {
				handleNoteOff(note: note) // Velocity 0 = Note Off
			}
		case 0x80: // Note Off
			handleNoteOff(note: note)
		case 0xB0: // Control Change
			handleCC(controller: note, value: velocity)
		default:
			break
		}
	}

	// MARK: - Note On

	private func handleNoteOn(note: UInt8, velocity: UInt8) {
		guard let binding = MIDIControlMap.shared.binding(for: note) else {
			// No binding yet — auto-bind this note to the next available
			// grid position so the device "just works" on connect.
			autoBindNoteIfNeeded(note, velocity: velocity)
			return
		}

		switch binding.action {
		case .playPad(let position):
			// Visual feedback: flash the pad like a finger tap.
			// Grid position N maps to padIndex "NN" (e.g. position 1 → "01").
			let padIndex = String(format: "%02d", position)
			MIDIPadPressState.shared.press(padIndex)
			playPad(position: position, velocity: velocity)
		case .toggleRepeat:
			RepeatState.shared.isRepeating.toggle()
		default:
			break
		}
	}

	/// Auto-binds a MIDI note to the next available grid position.
	/// Called when a note arrives with no existing binding, so any USB-C /
	/// Bluetooth MIDI device works immediately without manual setup.
	/// On iPad, up to `maxPositions` (20) positions are available;
	/// on iPhone, 16.
	private func autoBindNoteIfNeeded(_ note: UInt8, velocity: UInt8) {
		// Don't rebind if a binding appeared between the check above and now.
		if MIDIControlMap.shared.binding(for: note) != nil {
			return
		}

		// Collect positions already bound.
		let boundPositions = Set(
			MIDIControlMap.shared.bindings.compactMap { binding -> Int? in
				if case .playPad(let position) = binding.action {
					return position
				}
				return nil
			}
		)

		// Find the first free position (1..maxPositions).
		for position in 1...maxPositions where !boundPositions.contains(position) {
			let binding = MIDIBinding(
				midiNote: note,
				action: .playPad(position: position)
			)
			MIDIControlMap.shared.set(binding)
			print("🎹 MIDI: auto-bound note \(note) → Position \(position)")

			// Trigger the press visual + sound immediately.
			let padIndex = String(format: "%02d", position)
			MIDIPadPressState.shared.press(padIndex)
			playPad(position: position, velocity: velocity)
			return
		}

		print("🎹 MIDI: all \(maxPositions) positions bound — note \(note) ignored")
	}

	/// Play the sound currently at the given grid position.
	/// Velocity (0–127) is applied directly to the sampler call without
	/// mutating shared cached state, so rapid hits never race on volume.
	private func playPad(position: Int, velocity: UInt8) {
		guard let trackName = trackNameForPosition?(position),
			  !trackName.isEmpty else {
			// No sound at this position — nothing to play.
			return
		}

		let player = AudioKitPlayerPool.shared.player(for: trackName, volume: 1.0)

		// Convert MIDI velocity (0–127) to a 0…1 volume multiplier.
		let velVolume = Float(velocity) / 127.0
		player.baseVolume = velVolume

		if RepeatState.shared.isRepeating {
			player.startNoteRepeat()
		} else {
			player.play()
		}
	}

	// MARK: - Note Off

	private func handleNoteOff(note: UInt8) {
		// Stop any note-repeat that might be running when the controller pad is released.
		AudioKitPlayerPool.shared.stopAllNoteRepeats()
	}

	// MARK: - Control Change

	private func handleCC(controller: UInt8, value: UInt8) {
		// CC mapping reserved for future phase (knobs → volume, etc.)
	}
}
