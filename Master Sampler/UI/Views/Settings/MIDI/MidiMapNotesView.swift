//
//  MidiMapNotesView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/12/26.
//

import SwiftUI
import CoreMIDI
import CoreData

/// Map Notes toggle + flat mini pads grid + Clear All button.
/// Only shown when a MIDI device is connected.
struct MidiMapNotesView: View {

	let isConnected: Bool
	let activeDevice: DeviceModel
	let isiPad: Bool

	@ObservedObject private var controlMap = MIDIControlMap.shared

	/// When Map Notes is ON, tapping a pad sets this to that position,
	/// then the next MIDI Note On binds that note to .playPad(position:).
	@State private var mapNotesEnabled = false
	@State private var learnPendingPosition: Int? = nil

	/// Whether the Clear All confirmation alert is showing.
	@State private var showResetAlert = false

	@StateObject private var loader = SoundsLoader()
	@State private var soundsByDevice: [SoundModel] = []

	/// Shared bank state with PadsView so the grid shows the selected bank.
	@AppStorage("selectedMIDISet") var selectedSet: String = "Set 1"

	/// Device accent color for bound pads (Ableton-style flat color).
	private var deviceColor: Color {
		switch activeDevice {
		case .dv14:  return AppColors.GREEN      // DD-14
		case .dv5:   return AppColors.ORANGE     // SK-5
		case .dv55:  return AppColors.RED        // DD-55
		case .dvj:   return AppColors.BLUE       // DJX
		case .dv21:  return AppColors.YELLOW     // SA-21
		case .dvcl:  return AppColors.PURPLE     // URBAN-CLASSIC
		case .dvcz:  return AppColors.RED        // CZ-230S
		case .maker: return AppColors.GREEN2     // MAKER
		}
	}

	// MARK: - Grid Layout

	private var gridCols: Int { isiPad ? 4 : 3 }
	private var gridRows: Int { isiPad ? 5 : 5 }
	private var gridTotalPads: Int { gridCols * gridRows }
	private var gridSpacing: CGFloat { isiPad ? 8 : 5 }

	/// Cell size — larger to make pads easier to tap.
	private var cellSize: CGFloat { isiPad ? 80 : 66 }

	private var gridWidth: CGFloat {
		if isiPad {
			return 4 * cellSize + 3 * gridSpacing
		} else {
			return 3 * cellSize + 2 * gridSpacing
		}
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 16) {
			// MARK: - Map Notes toggle
			HStack(alignment: .center, spacing: 12) {
				CText(
					text: "Map Notes",
					size: isiPad ? 14 : 13,
					color: AppColors.WHITE
				)

				Spacer()

				Toggle("", isOn: $mapNotesEnabled)
				.tint(mapNotesEnabled ? deviceColor : AppColors.MINI_TEXT_OFF)
				.labelsHidden()
			}
			.padding(.vertical, 4)

			Divider(height: 1, paddingTop: 5, paddingBottom: 5)

			// MARK: - Flat Mini Pads Grid
			VStack(alignment: .leading, spacing: 8) {
				CText(
					text: mapNotesEnabled ? "MAP NOTES" : "PAD GRID",
					size: isiPad ? 11 : 10,
					color: mapNotesEnabled ? deviceColor : AppColors.GRAY_LIGHTER
				)

				LazyVGrid(
					columns: Array(
						repeating: GridItem(.flexible(), spacing: gridSpacing),
						count: gridCols
					),
					spacing: gridSpacing
				) {
					ForEach(1...gridTotalPads, id: \.self) { position in
						MiniPadCell(
							position: position,
							soundName: trackNameForPosition(position),
							midiNote: midiNoteForPosition(position),
							isMapMode: mapNotesEnabled,
							isLearning: learnPendingPosition == position,
							deviceColor: deviceColor,
							isiPad: isiPad,
							onRemove: {
								MIDIControlMap.shared.removeBinding(for: position)
							}
						)
						.onTapGesture {
							guard mapNotesEnabled else { return }
							if learnPendingPosition == position {
								learnPendingPosition = nil // cancel learn
							} else {
								learnPendingPosition = position // start learn
							}
						}
					}
				}
				.frame(width: gridWidth)
			}
			.padding(.vertical, 4)

			// MARK: - Clear All button (outside the grid)
			HStack(alignment: .center) {
				Spacer()
				Button(action: { showResetAlert = true }) {
					CText(
						text: "CLEAR ALL",
						size: isiPad ? 11 : 10,
						color: AppColors.RED
					)
				}
				.buttonStyle(.plain)
				.alert("Clear all MIDI bindings?", isPresented: $showResetAlert) {
					Button("Cancel", role: .cancel) { }
					Button("Clear All", role: .destructive) {
						MIDIControlMap.shared.clearAll()
					}
				} message: {
					CText(
						text: "This will remove all MIDI note bindings for pads and device/bank switching.",
						size: isiPad ? 10 : 9,
						color: AppColors.GRAY_LIGHTER
					)
				}
				Spacer()
			}
			.padding(.vertical, 8)
			.onAppear {
				// Load sounds for the selected device so the mini grid can show
				// the sound text mapped to each grid position.
				loadSounds()

				// Route incoming MIDI notes for learn mode binding.
				MIDIManager.shared.onMIDIMessage = { status, note, velocity in
					// If in learn mode, capture the note for binding instead of routing to MIDIMapper.
					if let pendingPosition = learnPendingPosition {
						let command = status & 0xF0
						if command == 0x90, velocity > 0 { // Note On
							let binding = MIDIBinding(
								midiNote: note,
								action: .playPad(position: pendingPosition)
							)
							MIDIControlMap.shared.set(binding)
							print("🎹 MIDI Learn: note \(note) → Position \(pendingPosition)")
							learnPendingPosition = nil
						} else {
							MIDIMapper.shared.handle(status: status, note: note, velocity: velocity)
						}
					} else {
						MIDIMapper.shared.handle(status: status, note: note, velocity: velocity)
					}
				}
			}
			.onChange(of: activeDevice) { _ in
				loadSounds()
			}
			.onChange(of: selectedSet) { _ in
				loadSounds()
			}
		}
	}

	/// Formats a set name (e.g. "Set 1" → "set_1") for dictionary lookup.
	private func formatSet(setName: String) -> String {
		let lowercased = setName.lowercased()
		return lowercased.replacingOccurrences(of: " ", with: "_")
	}

	/// Returns the bound MIDI note number for a grid position, or nil if none.
	private func midiNoteForPosition(_ position: Int) -> UInt8? {
		return MIDIControlMap.shared.bindings
			.compactMap { binding -> (note: UInt8, pos: Int)? in
				if case .playPad(let pos) = binding.action {
					return (binding.midiNote, pos)
				}
				return nil
			}
			.first { $0.pos == position }?
			.note
	}

	// MARK: - Sound Loading

	private func loadSounds() {
		let dataSetsFile: DEVICE_SETS_FILES_ENUM
		switch activeDevice {
		case .dv14:
			dataSetsFile = isiPad ? .dv14_t_data_sets : .dv14_data_sets
		case .dv55:
			dataSetsFile = isiPad ? .dv55_t_data_sets : .dv55_data_sets
		case .dvj:
			dataSetsFile = isiPad ? .dvj_t_data_sets  : .dvj_data_sets
		case .dv5:
			dataSetsFile = isiPad ? .dv5_t_data_sets  : .dv5_data_sets
		default:
			dataSetsFile = isiPad ? .dv14_t_data_sets : .dv14_data_sets
		}

		let allSounds = loader.loadSets(filename: dataSetsFile, device: activeDevice)
		let key = formatSet(setName: selectedSet)
		soundsByDevice = allSounds[key] ?? []
	}

	/// Returns the sound name mapped to a grid position, or nil if none.
	private func trackNameForPosition(_ position: Int) -> String? {
		return positionSoundMap()[position]
	}

	/// Builds a position → sound name map for the mini grid.
	/// Matches PadsView.midiTrackNameMap() layout exactly:
	///   iPad (4×5): Dynamics at 1,2,3,5,6,7,9,10,11,13,14,15 → soundsByDevice[0-11]
	///               Base at 4,8,12,16 → device-specific track names
	///               Aux at 17,18,19,20 → device-specific track names
	///   iPhone (3×5): Dynamics at 1,2,4,5,7,8,10,11 → soundsByDevice[0-7]
	///                 Base at 3,6,9,12 → device-specific track names
	///                 Aux at 13,14,15 → device-specific track names
	private func positionSoundMap() -> [Int: String] {
		var map: [Int: String] = [:]

		if activeDevice == .maker {
			// MAKER: sequential positions 1…totalPads from maker sounds.
			// Maker sounds live in Core Data; SettingsMIDIView doesn't have
			// direct access, so positions show index only (no sound text).
			for position in 1...gridTotalPads {
				map[position] = nil
			}
			return map
		}

		// MARK: - Dynamics
		if isiPad {
			let dynamicsPositions = [1, 2, 3, 5, 6, 7, 9, 10, 11, 13, 14, 15]
			for (arrayIndex, position) in dynamicsPositions.enumerated() {
				guard arrayIndex < soundsByDevice.count else { break }
				let soundName = soundsByDevice[arrayIndex].name
				map[position] = SoundRepository.shared.text(for: activeDevice, name: soundName)
			}
		} else {
			let dynamicsPositions = [1, 2, 4, 5, 7, 8, 10, 11]
			for (arrayIndex, position) in dynamicsPositions.enumerated() {
				guard arrayIndex < soundsByDevice.count else { break }
				let soundName = soundsByDevice[arrayIndex].name
				map[position] = SoundRepository.shared.text(for: activeDevice, name: soundName)
			}
		}

		// MARK: - Base pads
		let deviceKey = activeDevice.rawValue
		let baseTracks: [String: [Int: String]] = [
			"dv14": isiPad ? [4: "dv14_tom_2",   8: "dv14_snare_2", 12: "dv14_snare_1", 16: "dv14_snare_6"]
			               : [3: "dv14_tom_2",   6: "dv14_snare_2", 9: "dv14_snare_1",  12: "dv14_snare_6"],
			"dv5":  isiPad ? [4: "dv5_bongo_1",  8: "dv5_bongo_2",  12: "dv5_laser_gun",16: "dv5_lion"]
			               : [3: "dv5_bongo_1",  6: "dv5_bongo_2",  9: "dv5_laser_gun", 12: "dv5_lion"],
			"dv55": isiPad ? [4: "dv55_timbal_2",8: "dv55_snare_1", 12: "dv55_snare_3", 16: "dv55_snare_6"]
			               : [3: "dv55_timbal_2",6: "dv55_snare_1", 9: "dv55_snare_3",  12: "dv55_snare_6"],
			"dvj":  isiPad ? [4: "dvj_tom_1",    8: "dvj_snare_7",  12: "dvj_snare_4",  16: "dvj_snare_1"]
			               : [3: "dvj_tom_1",    6: "dvj_snare_7",  9: "dvj_snare_4",   12: "dvj_snare_1"],
		]
		if let baseMap = baseTracks[deviceKey] {
			for (position, trackName) in baseMap {
				if position <= gridTotalPads {
					map[position] = SoundRepository.shared.text(for: activeDevice, name: trackName)
				}
			}
		}

		// MARK: - Aux pads
		let auxTracks: [String: [Int: String?]] = [
			"dv14": isiPad ? [17: nil,         18: "dv14_applause",       19: "dv14_conga_reverb_1", 20: "dv14_jungle_1"]
			               : [13: nil,         14: "dv14_conga_reverb_1", 15: "dv14_jungle_1"],
			"dv5":  isiPad ? [17: "dv5_dog_1", 18: "dv5_laser_gun_4",     19: "dv5_vocal_ahh_4",     20: "dv5_dog_10"]
			               : [13: "dv5_dog_1", 14: "dv5_vocal_ahh_4",     15: "dv5_dog_10"],
			"dv55": isiPad ? [17: nil,         18: "dv55_rimshot_2",      19: "dv55_cuica_2",        20: "dv55_siren_stab_2"]
			               : [13: nil,         14: "dv55_cuica_2",        15: "dv55_siren_stab_2"],
			"dvj":  isiPad ? [17: nil,         18: "dvj_eagle_2",         19: "dvj_vocal_ahh_1",     20: "dvj_cowboy_3"]
			               : [13: nil,         14: "dvj_vocal_ahh_1",     15: "dvj_cowboy_3"],
		]
		if let auxMap = auxTracks[deviceKey] {
			for (position, trackName) in auxMap {
				if position <= gridTotalPads, let trackName = trackName {
					map[position] = SoundRepository.shared.text(for: activeDevice, name: trackName)
				}
			}
		}

		return map
	}
}

/// A single mini pad cell in the flat MIDI pad grid.
/// Shows pad index, bound MIDI note number, and mapped sound name.
/// When Map Notes is ON and this pad is learning, it pulses briefly.
/// When Map Notes is ON and the pad is bound, a small remove (x) button appears at top-right.
struct MiniPadCell: View {
	let position: Int
	let soundName: String?
	let midiNote: UInt8?
	let isMapMode: Bool
	let isLearning: Bool
	let deviceColor: Color
	let isiPad: Bool
	let onRemove: () -> Void

	/// Subtle pulse state for learn mode.
	@State private var pulse: Bool = false

	private var padIndex: String {
		String(format: "%02d", position)
	}

	private var isBound: Bool {
		midiNote != nil
	}

	var body: some View {
		let isBoundAndMapMode = isBound && isMapMode

		VStack(spacing: 2) {
			// Pad index (top-left) + Remove button (top-right)
			HStack {
				CText(
					text: padIndex,
					size: isiPad ? 9 : 8,
					color: isBound ? AppColors.WHITE : AppColors.GRAY_LIGHTER
				)
				Spacer()

				// Remove (x) button — only on bound pads when Map Notes is ON
				if isBoundAndMapMode {
					Button(action: onRemove) {
						CText(
							text: "×",
							size: isiPad ? 13 : 12,
							color: AppColors.WHITE
						)
					}
					.buttonStyle(.plain)
					.frame(width: isiPad ? 26 : 24, height: isiPad ? 26 : 24)
					.background(Circle().fill(AppColors.WHITE.opacity(0.2)))
					.clipShape(Circle())
				}
			}

			// Bound MIDI note number
			if let note = midiNote, isMapMode {
				CText(
					text: "[\(note)]",
					size: isiPad ? 7 : 6,
					color: deviceColor.opacity(0.8)
				)
			}

			// Sound name (centered, larger when bound)
			if isBound {
				if let soundName = soundName, !soundName.isEmpty {
					CText(
						text: soundName,
						size: isiPad ? 8 : 7,
						color: AppColors.WHITE,
						lineLimit: 1
					)
				}
			} else if isMapMode {
				// Unbound slot — prompt user to tap to add a MIDI note
				CText(
					text: "tap to add",
					size: isiPad ? 7 : 6,
					color: AppColors.GRAY_LIGHTER
				)
			}
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.aspectRatio(1, contentMode: .fit)
		.padding(5) // inner padding on each side
		.background(
			isLearning
				? deviceColor.opacity(0.35)
				: (isBound ? deviceColor.opacity(0.15) : Color.black.opacity(0.4))
		)
		.cornerRadius(4)
		.overlay(
			RoundedRectangle(cornerRadius: 4)
				.stroke(
					isLearning ? deviceColor : (isBound ? deviceColor.opacity(0.4) : Color.clear),
					lineWidth: isLearning ? 1.5 : (isBound ? 0.5 : 0)
				)
		)
		.scaleEffect(
			isLearning ? (pulse ? 1.02 : 1.0) : 1.0,
			anchor: .center
		)
		.animation(
			isLearning ?
			Animation.easeInOut(duration: 0.6).repeatForever(autoreverses: true) :
			nil,
			value: pulse
		)
		.onChange(of: isLearning) { newValue in
			if newValue {
				pulse = true
			}
		}
	}
}
