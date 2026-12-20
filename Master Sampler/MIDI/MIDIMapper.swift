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

	/// Closures set by the active view so MIDI can switch devices / banks.
	var onNextDevice: (() -> Void)?
	var onPreviousDevice: (() -> Void)?
	var onNextSet: (() -> Void)?
	var onPreviousSet: (() -> Void)?
	var onSwitchDevice: ((DeviceModel) -> Void)?
	var onSwitchBank: ((String) -> Void)?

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
			// Unbound note — ignore. Mappings are only created via Learn
			// mode in Settings → MIDI, never auto-created.
			return
		}

		switch binding.action {
		case .playPad(let position):
			// Visual feedback: flash the pad like a finger tap.
			// Grid position N maps to padIndex "NN" (e.g. position 1 → "01").
			let padIndex = String(format: "%02d", position)
			MIDIPadPressState.shared.press(padIndex)
			playPad(position: position, noteNumber: note, velocity: velocity)
		case .toggleRepeat:
			RepeatState.shared.isRepeating.toggle()
		case .cycleRepeatLevel:
			RepeatState.shared.cycleRepeatLevel()
		case .cycleVolumeLevel:
			VolumeState.shared.cycleVolumeLevel()
		case .nextDevice:
			onNextDevice?()
		case .previousDevice:
			onPreviousDevice?()
		case .nextSet:
			onNextSet?()
		case .previousSet:
			onPreviousSet?()
		case .switchDevice(let device):
			onSwitchDevice?(device)
		case .switchBank(let bank):
			onSwitchBank?(bank)
		case .masterVolume:
			break // CC volume nudge — not implemented yet
		case .makerEdit:
			break // handled by the UI layer
		}
	}

	/// Play the sound currently at the given grid position.
	///
	/// Drum samples are always played at note 60 on the sampler so they sound
	/// at their original pitch — just like touch pads. The real MIDI note
	/// number is only used for binding/mapping, not for playback pitch.
	private func playPad(position: Int, noteNumber: UInt8, velocity: UInt8) {
		guard let trackName = trackNameForPosition?(position),
			  !trackName.isEmpty else {
			// No sound at this position — nothing to play.
			return
		}

		// Counter pads (e.g. "dv14_counter") are driven by PadCounter itself
		// via MIDIPadPressState (already pressed by the caller), which plays
		// count_1...count_4 incrementally like a finger tap. Playing the
		// literal track here would sound the static "_counter" sample.
		guard !trackName.hasSuffix("_counter") else { return }

		let player = AudioKitPlayerPool.shared.player(for: trackName, volume: 1.0)

		// Convert MIDI velocity (0–127) to a 0…1 volume multiplier.
		let velVolume = Float(velocity) / 127.0
		player.baseVolume = velVolume

		if RepeatState.shared.isRepeating {
			// Play immediately on first hit, then start repeating at the
			// interval. Without the immediate play(), the very first MIDI
			// note in repeat mode is silent until the first timer tick.
			player.play(noteNumber: 60, velocity: velocity, stopFirst: true)
			player.startNoteRepeat()
		} else {
			// Always play note 60 on the sampler (original pitch, no
			// transposition). stopFirst: true → clean retrigger per voice.
			// Polyphony works via round-robin voice allocation in the pool.
			player.play(noteNumber: 60, velocity: velocity, stopFirst: true)
		}
	}

	// MARK: - Note Off

	private func handleNoteOff(note: UInt8) {
		// Stop any note-repeat that might be running when the controller pad is released.
		AudioKitPlayerPool.shared.stopAllNoteRepeats()

		// Clear the visual press state when the MIDI key is released, so a
		// held key keeps the pad lit only while it's actually held down.
		if let binding = MIDIControlMap.shared.binding(for: note),
		   case .playPad(let position) = binding.action {
			let padIndex = String(format: "%02d", position)
			MIDIPadPressState.shared.release(padIndex)
		}
	}

	// MARK: - Control Change

	private func handleCC(controller: UInt8, value: UInt8) {
		// CC mapping reserved for future phase (knobs → volume, etc.)
	}
}
