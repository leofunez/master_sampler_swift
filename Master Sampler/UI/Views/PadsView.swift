//
//  PadsView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 5/05/25.
//

import SwiftUI
import CoreData

struct PadsView: View {
	@Binding var selectedDevice: DeviceModel

	// Core Data access so MIDI device switching can persist the choice
	// exactly like tapping DevicesButtons does (DevicesButtons.swift).
	@Environment(\.managedObjectContext) private var viewContext

	@FetchRequest(entity: DeviceEnt.entity(), sortDescriptors: []) private var currentDeviceDB: FetchedResults<DeviceEnt>

	// Pad Bank
	@State private var dataSetsFile: DEVICE_SETS_FILES_ENUM = .dv14_data_sets
	@State private var setListButtonsByDevice: [String] = ["Set 1", "Set 2", "Set 3", "Set 4"]
	@AppStorage("selectedMIDISet") var selectedSet: String = "Set 1"
	@State private var setListMaker: [String] = [
		"Set 1",
		"Set 2",
		"Set 3",
		"Set 4",
		"Set 5",
		"Set 6",
		"Set 7",
		"Set 8"
	]
	@State private var selectedMakerSet: String = "Set 1"

	// Sounds
	@StateObject private var loader = SoundsLoader()
	@State private var soundsByDevice: [SoundModel] = []

	// When false, pads/banks are hidden while sounds are prewarmed so the
	// first tap never blocks on file I/O.
	@State private var isBankReady = false

	// Maker
	@State private var makerEditMode: Bool = false
	@State private var makerIsEditable: Bool = false

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	init(
		selectedDevice: Binding<DeviceModel>
	) {
		_selectedDevice = selectedDevice
	}

	func setSetFileByDevice(device: DeviceModel = .dv14) {
		switch device {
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
	}

	func setSetListButtons(device: DeviceModel = .dv14) {
		// Reset to Set 1
		selectedSet = "Set 1"
		// Load sounds
		loadSounds(newSet: selectedSet)

		// Update SET button list and the sounds filename by selected device
		switch device {
		case .dv14:
			setListButtonsByDevice = ["Set 1", "Set 2", "Set 3", "Set 4", "Set 5"]
		case .dv5:
			setListButtonsByDevice = ["Set 1", "Set 2", "Set 3", "Set 4", "Set 5"]
		case .dv55:
			setListButtonsByDevice = ["Set 1", "Set 2", "Set 3", "Set 4", "Set 5"]
		case .dvj:
			setListButtonsByDevice = ["Set 1", "Set 2", "Set 3", "Set 4", "Set 5"]
		default:
			setListButtonsByDevice = []
		}
	}

	func formatSet(setName: String) -> String {
		let lowercased = setName.lowercased()
		let formatted = lowercased.replacingOccurrences(of: " ", with: "_")

		return formatted
	}

	func loadSounds(newSet: String = "Set 1") {
		let allSounds = loader.loadSets(filename: dataSetsFile, device: selectedDevice)
		soundsByDevice = []
		soundsByDevice = allSounds[formatSet(setName: newSet)] ?? []
	}

	/// Prewarm the current sounds with each sound's own volume from the
	/// .json (not a fixed 1.0), then reveal the bank. Single place for the
	/// three call sites (appear, device change, set change).
	func prewarmCurrentSounds() {
		let tracks = soundsByDevice.map { sound in
			(name: sound.name, volume: Float(sound.volume))
		}
		AudioKitPlayerPool.shared.prewarm(tracks: tracks) {
			isBankReady = true
		}

		// Register MIDI position resolver so MIDI notes map to the current
		// grid position. Covers Dynamics (from soundsByDevice), Base pads,
		// and Aux pads — not just the first 8 Dynamics sounds.
		let midiPositionMap = midiTrackNameMap()
		MIDIMapper.shared.trackNameForPosition = { position in
			midiPositionMap[position]
		}
		// iPad has 20 grid positions (12 Dynamics + 4 Base + 4 Aux),
		// iPhone has 16 (8 Dynamics + 4 Base + 4 Aux).
		MIDIMapper.shared.maxPositions = isiPad ? 20 : 16
	}

	/// Builds a complete position → track name map for all grid positions.
	///
	/// iPhone layout:
	///   Dynamics: positions 1, 2, 4, 5, 7, 8, 10, 11  → soundsByDevice[0-7]
	///   Base:     positions 3, 6, 9, 12               → hardcoded per device
	///   Aux:      positions 13, 14, 15                → hardcoded per device
	///   Position 16 → unassigned
	///
	/// iPad layout:
	///   Dynamics: positions 1, 2, 3, 5, 6, 7, 9, 10, 11, 13, 14, 15 → soundsByDevice[0-11]
	///   Base:     positions 4, 8, 12, 16                            → hardcoded per device
	///   Aux:      positions 17, 18, 19, 20                          → hardcoded per device
	private func midiTrackNameMap() -> [Int: String] {
		var map: [Int: String] = [:]

		if isiPad {
			// iPad: Dynamics occupy positions 1,2,3,5,6,7,9,10,11,13,14,15
			let dynamicsPositions = [1, 2, 3, 5, 6, 7, 9, 10, 11, 13, 14, 15]
			for (arrayIndex, position) in dynamicsPositions.enumerated() {
				guard arrayIndex < soundsByDevice.count else { break }
				map[position] = soundsByDevice[arrayIndex].name
			}

			// iPad Base pads: positions 4, 8, 12, 16
			let deviceKey = selectedDevice.rawValue
			let baseTracks: [String: [Int: String]] = [
				"dv14": [4: "dv14_tom_2",   8: "dv14_snare_2", 12: "dv14_snare_1", 16: "dv14_snare_6"],
				"dv5":  [4: "dv5_bongo_1",  8: "dv5_bongo_2",  12: "dv5_laser_gun",16: "dv5_lion"],
				"dv55": [4: "dv55_timbal_2",8: "dv55_snare_1", 12: "dv55_snare_3", 16: "dv55_snare_6"],
				"dvj":  [4: "dvj_tom_1",    8: "dvj_snare_7",  12: "dvj_snare_4",  16: "dvj_snare_1"],
			]
			if let baseMap = baseTracks[deviceKey] {
				for (position, trackName) in baseMap {
					map[position] = trackName
				}
			}

			// iPad Aux pads: positions 17, 18, 19, 20
			// Note: position 17 is a PadCounter (non-playable) for dv14, dv55, dvj.
			// dv5 starts its Aux at position 17 with a real Pad.
			let auxTracks: [String: [Int: String]] = [
				"dv14": [18: "dv14_applause", 19: "dv14_conga_reverb_1", 20: "dv14_jungle_1"],
				"dv5":  [17: "dv5_dog_1",      18: "dv5_laser_gun_4",     19: "dv5_vocal_ahh_4", 20: "dv5_dog_10"],
				"dv55": [18: "dv55_rimshot_2", 19: "dv55_cuica_2",        20: "dv55_siren_stab_2"],
				"dvj":  [18: "dvj_eagle_2",   19: "dvj_vocal_ahh_1",     20: "dvj_cowboy_3"],
			]
			if let auxMap = auxTracks[deviceKey] {
				for (position, trackName) in auxMap {
					map[position] = trackName
				}
			}
		} else {
			// iPhone: Dynamics at positions 1, 2, 4, 5, 7, 8, 10, 11
			let dynamicsPositions = [1, 2, 4, 5, 7, 8, 10, 11]
			for (arrayIndex, position) in dynamicsPositions.enumerated() {
				guard arrayIndex < soundsByDevice.count else { break }
				map[position] = soundsByDevice[arrayIndex].name
			}

			// iPhone Base pads: positions 3, 6, 9, 12
			let deviceKey = selectedDevice.rawValue
			let baseTracks: [String: [Int: String]] = [
				"dv14": [3: "dv14_tom_2",   6: "dv14_snare_2", 9: "dv14_snare_1", 12: "dv14_snare_6"],
				"dv5":  [3: "dv5_bongo_1",  6: "dv5_bongo_2",  9: "dv5_laser_gun",12: "dv5_lion"],
				"dv55": [3: "dv55_timbal_2",6: "dv55_snare_1", 9: "dv55_snare_3", 12: "dv55_snare_6"],
				"dvj":  [3: "dvj_tom_1",    6: "dvj_snare_7",  9: "dvj_snare_4",  12: "dvj_snare_1"],
			]
			if let baseMap = baseTracks[deviceKey] {
				for (position, trackName) in baseMap {
					map[position] = trackName
				}
			}

			// iPhone Aux pads: positions 13, 14, 15
			let auxTracks: [String: [Int: String]] = [
				"dv14": [14: "dv14_conga_reverb_1", 15: "dv14_jungle_1"],
				"dv5":  [13: "dv5_dog_1",           14: "dv5_vocal_ahh_4", 15: "dv5_dog_10"],
				"dv55": [14: "dv55_cuica_2",        15: "dv55_siren_stab_2"],
				"dvj":  [14: "dvj_vocal_ahh_1",     15: "dvj_cowboy_3"],
			]
			if let auxMap = auxTracks[deviceKey] {
				for (position, trackName) in auxMap {
					map[position] = trackName
				}
			}
		}

		return map
	}

	var body: some View {
		GeometryReader { geometry in
			let screenWidth = geometry.size.width
			let buttonWidth = screenWidth / (isiPad ? 7 : 6)

			// Pad Bank
			HStack(alignment: .top) {
				BanksButtons(
					options: selectedDevice != .maker
					? setListButtonsByDevice
					: setListMaker,

					buttonWidth: buttonWidth,

					selectedDevice: $selectedDevice,

					selectedOption: selectedDevice != .maker
					? $selectedSet
					: $selectedMakerSet
				)

				Spacer()

				// Edit / Loop
				RepeatEditButtons(
					isEditDisabled: selectedDevice != .maker,
					buttonWidth: buttonWidth,
					isEditing: $makerEditMode,
					selectedDevice: $selectedDevice
				)
				// .Edit / Loop
			}
			.padding(.horizontal, isiPad ? 0 : 10)
			.frame(maxWidth: .infinity)
			// When device changed
			.onChange(of: selectedDevice) { _ in
				AudioKitPlayerPool.shared.stopAllNoteRepeats()

				// Clear the entire audio pool so no stale voices from the
				// previous device linger. This prevents cap exhaustion and
				// stale voice reuse that caused dropped first/second taps
				// after switching devices.
				AudioKitPlayerPool.shared.clearAll()

				isBankReady = false

				setSetListButtons(device: selectedDevice)
				setSetFileByDevice(device: selectedDevice)

				loadSounds(newSet: "Set 1")

				// Prewarm the new device's sounds so pad taps only trigger
				// `sampler.play()` (no file I/O).
				prewarmCurrentSounds()
				
				makerEditMode = false
				makerIsEditable = false
			}
			// When set changed
			.onChange(of: selectedSet) { _ in
				AudioKitPlayerPool.shared.stopAllNoteRepeats()

				loadSounds(newSet: selectedSet)

				// Prewarm the new set's sounds.
				prewarmCurrentSounds()
			}
			// Init
			.onAppear() {
				dataSetsFile = isiPad ? .dv14_t_data_sets : .dv14_data_sets
				setSetListButtons()

				// Prewarm the initial device's sounds so the first tap is instant.
				prewarmCurrentSounds()

				// Wire up MIDI device / bank switching so a controller can
				// change device or set without touching the screen.
				setupMIDIDeviceSwitching()
			}
			// .Pad Bank
		}
		.frame(maxHeight: 50)
		.padding(.bottom, isiPad ? 6 : 0)
		.allowsHitTesting(isBankReady)

		// Pads Grid
		if selectedDevice != .maker {
			if (!isiPad) {
				PadGrid(
					selectedDevice: $selectedDevice,
					selectedSet: $selectedSet,
					sounds: $soundsByDevice
				)
			} else {
				PadGridTablet(
					selectedDevice: $selectedDevice,
					selectedSet: $selectedSet,
					sounds: $soundsByDevice
				)
				.padding(.top, isiPad ? 10 : 0)
			}
		} else {
			MakerView(
				makerSelectedSet: $selectedMakerSet,
				isEditing: $makerEditMode,
				isEditable: $makerIsEditable
			)
			.padding(.top, isiPad ? 10 : 0)
		}
		// .Pads Grid
	}

	/// Wire up MIDI closures so a connected controller can switch device/bank.
	///
	/// Device order: maker → .dv14 → .dv5 → .dv55 → .dvj → (back to maker)
	/// Bank letters:
	///   MAKER:   A E B F C G D H   (8 banks → Sets 1–8)
	///   Devices: A B C D E          (5 banks → Sets 1–5)
	private func setupMIDIDeviceSwitching() {
		let midiDevices: [DeviceModel] = [.maker, .dv14, .dv5, .dv55, .dvj]

		MIDIMapper.shared.onNextDevice = {
			guard let idx = midiDevices.firstIndex(of: selectedDevice) else { return }
			let next = midiDevices[(idx + 1) % midiDevices.count]
			selectedDevice = next
		}

		MIDIMapper.shared.onPreviousDevice = {
			guard let idx = midiDevices.firstIndex(of: selectedDevice) else { return }
			let prev = midiDevices[(idx - 1 + midiDevices.count) % midiDevices.count]
			selectedDevice = prev
		}

		let makerBanks: [String] = ["A", "E", "B", "F", "C", "G", "D", "H"]   // 8 banks → Sets 1–8
		let deviceBanks: [String] = ["A", "B", "C", "D", "E"]                  // 5 banks → Sets 1–5

		MIDIMapper.shared.onNextSet = {
			let banks = selectedDevice == .maker ? makerBanks : deviceBanks
			guard !banks.isEmpty else { return }
			let currentSetNum = Int(selectedSet.replacingOccurrences(of: "Set ", with: "")) ?? 1
			let currentPos = max(0, min(banks.count - 1, currentSetNum - 1))
			let nextPos = (currentPos + 1) % banks.count
			selectedSet = "Set \(nextPos + 1)"
		}

		MIDIMapper.shared.onPreviousSet = {
			let banks = selectedDevice == .maker ? makerBanks : deviceBanks
			guard !banks.isEmpty else { return }
			let currentSetNum = Int(selectedSet.replacingOccurrences(of: "Set ", with: "")) ?? 1
			let currentPos = max(0, min(banks.count - 1, currentSetNum - 1))
			let prevPos = (currentPos - 1 + banks.count) % banks.count
			selectedSet = "Set \(prevPos + 1)"
		}

		// Direct device switch (learned .switchDevice bindings). Persist to
		// Core Data like DevicesButtons does on touch, then write the binding
		// so the .onChange(of: selectedDevice) reload path runs — this is
		// what actually swaps sounds and highlights the new device button.
		MIDIMapper.shared.onSwitchDevice = { device in
			let deviceEnt: DeviceEnt
			if let existing = currentDeviceDB.first {
				deviceEnt = existing
			} else {
				deviceEnt = DeviceEnt(context: viewContext)
			}
			deviceEnt.name = device.rawValue
			try? viewContext.save()

			selectedDevice = device
			print("🎹 MIDI: Switched device to \(device.rawValue)")
		}

		// Direct bank switch (learned .switchBank bindings). Preset banks
		// drive selectedSet (its .onChange reloads sounds); Maker banks
		// drive selectedMakerSet, which is bound into MakerView.
		MIDIMapper.shared.onSwitchBank = { bank in
			if selectedDevice == .maker {
				// Maker banks display as BankDoubleButtons ("A-E", "B-F", ...),
				// whose canonical letter→Set map (BankDoubleButton.mapBanks)
				// differs from MidiMapBanks' display order
				// ["A","E","B","F","C","G","D","H"]. An index lookup would map
				// e.g. "E" to Set 2 instead of Set 5, so map explicitly.
				let makerBankSets: [String: String] = [
					"A": "Set 1",
					"B": "Set 2",
					"C": "Set 3",
					"D": "Set 4",
					"E": "Set 5",
					"F": "Set 6",
					"G": "Set 7",
					"H": "Set 8"
				]
				// Maker double banks pair letters (A-E, B-F, C-G, D-H): a note
				// bound to a letter toggles within its pair when the current
				// bank is already in that pair, and selects its own letter
				// otherwise. E.g. a note bound to "A": C -> A -> E -> A...
				// (mirrors BankDoubleButton.toggleActive() touch behaviour).
				let makerBankPairs: [[String]] = [
					["A", "E"],
					["B", "F"],
					["C", "G"],
					["D", "H"]
				]

				guard let pair = makerBankPairs.first(
					where: { $0.contains(bank) }
				) else {
					return
				}

				let makerSetLetters: [String: String] = Dictionary(
					uniqueKeysWithValues: makerBankSets.map { ($1, $0) }
				)

				let resolvedBank: String

				if let currentBank = makerSetLetters[selectedMakerSet], pair.contains(currentBank) {
					resolvedBank = currentBank == pair[0] ? pair[1] : pair[0]
				} else {
					resolvedBank = bank
				}

				guard let setName = makerBankSets[resolvedBank] else { return }

				selectedMakerSet = setName
				print("🎹 MIDI: Switched bank to \(resolvedBank) (\(setName))")
			} else {
				guard let index = deviceBanks.firstIndex(of: bank) else { return }

				selectedSet = "Set \(index + 1)"
				print("🎹 MIDI: Switched bank to \(bank) (Set \(index + 1))")
			}
		}
	}
}
