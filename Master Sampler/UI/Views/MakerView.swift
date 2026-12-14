//
//  MakerView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 4/05/25.
//

import SwiftUI
import CoreData

struct DeletePadView: View {
	var body: some View {
		Button(action: {
		}, label: {
			Image(systemName: "xmark")
				.font(.system(size: 14, weight: .bold))
				.foregroundColor(.white.opacity(0.8))
		})
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.padding(.vertical, 10)
		.padding(.horizontal, 12)
		.background(
			RoundedRectangle(cornerRadius: 6)
				.fill(.black.opacity(0.4))
		)
		.overlay(
			RoundedRectangle(cornerRadius: 6)
				.stroke(.white, lineWidth: 1)
		)
	}
}

struct MakerView: View {
	@Binding var makerSelectedSet: String

	@Binding var isEditing: Bool
	@Binding var isEditable: Bool

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	@State private var selectedSound: SoundModel = SoundModel(
		name: "", text: "", device: .dv14, volume: 1.0
	)
	@State private var selectedIndex: Int = 0
	@State private var makerAddSound: Bool = false
	@State private var selectedMakerTab: DeviceModel = .dv5
	@State private var hasLoadedMakerSounds: Bool = false
	@State private var makerSounds: [String: [SoundModel]] = {
		let emptySound = SoundModel(name: "", text: "", device: .dv14, volume: 0.0)

		// Set 15 pads for iPhone and 20 for iPad
		let totalPads: Int = DeviceState.shared.isiPad ? 20 : 15

		// Creates an empty grid with sound model
		let emptyArray = (0..<totalPads).map { _ in
			SoundModel(name: "", text: "", device: .dv14, volume: 0.0)
		}

		// All Banks availables in Maker. No more to add is needed!
		// When another Set or Bank is added, we need to clear the entity to see the changes.
		return [
			"Set 1": emptyArray,
			"Set 2": emptyArray,
			"Set 3": emptyArray,
			"Set 4": emptyArray,
			"Set 5": emptyArray,
			"Set 6": emptyArray,
			"Set 7": emptyArray,
			"Set 8": emptyArray,
		]
	}()

	func insertSound(_ sound: SoundModel, into setName: String, at index: Int) {
		if var setSounds = makerSounds[setName] {
			guard index >= 0, index <= setSounds.count else { return }
			setSounds.insert(sound, at: index)
			// Keep the pad count fixed: drop the element that shifted past index.
			if index + 1 < setSounds.count {
				setSounds.remove(at: index + 1)
			}
			// Re-assign to trigger UI update
			makerSounds[setName] = setSounds
		}

		updateMIDIPositionResolver()
	}

	// App background (Dark / White / Gray), persisted via BackgroundEnt.
	@ObservedObject private var backgroundState = BackgroundColorState.shared

	// MARK: CORE DATA - Maker
	@Environment(\.managedObjectContext) private var viewContext
	// CORE DATA -> GET
	@FetchRequest(entity: MakerBanksEnt.entity(), sortDescriptors: [])
	private var MakerBanksDB: FetchedResults<MakerBanksEnt>

	func printMakerBanksDB() {
		for bank in MakerBanksDB {
			if let data = bank.sounds,
			   let decoded = try? JSONDecoder().decode([String: [SoundModel]].self, from: data) {
				do {
					let jsonData = try JSONEncoder().encode(decoded)
					if let jsonString = String(data: jsonData, encoding: .utf8) {
						print("======== MakerBanksDB ========")
						print(jsonString)
					}
				} catch {
					print("❌ JSON encoding error: \(error)")
				}
			} else {
				print("⚠️ Could not decode sounds from bank")
			}
		}
	}

	func loadMakerSounds() {
		let fetchRequest: NSFetchRequest<MakerBanksEnt> = MakerBanksEnt.fetchRequest()

		do {
			let dataFetched = try viewContext.fetch(fetchRequest)

			for entity in dataFetched {
				if let data = entity.sounds,
				   let sounds = try? JSONDecoder().decode([String: [SoundModel]].self, from: data) {
					makerSounds = sounds
				}
			}
		} catch {
			print("❌ Failed to fetch MakerBanksEnt: \(error)")
		}

		updateMIDIPositionResolver()
	}

	func saveMakerSounds() {
		// Encode off the main thread so pad taps never block on JSON serialization.
		let soundsSnapshot = makerSounds
		DispatchQueue.global(qos: .userInitiated).async {
			guard let encodedData = try? JSONEncoder().encode(soundsSnapshot) else {
				print("❌ Failed to encode maker sounds")
				return
			}

			// Core Data mutations must run on the context's queue (main).
			self.viewContext.perform {
				let entityName = "MakerBanksEnt"

				// Remove any stale entities so only ONE row ever exists —
				// prevents unbounded growth and last-one-wins data conflicts.
				let fetchRequest: NSFetchRequest<NSFetchRequestResult> = MakerBanksEnt.fetchRequest()
				do {
					let existing = try self.viewContext.fetch(fetchRequest)
					for case let object as NSManagedObject in existing {
						self.viewContext.delete(object)
					}

					guard let entity = NSEntityDescription.insertNewObject(
						forEntityName: entityName, into: self.viewContext
					) as? NSManagedObject else {
						print("❌ Failed to create entity \(entityName)")
						return
					}
					entity.setValue(encodedData, forKey: "sounds")
					try self.viewContext.save()
					print("✅ Maker sounds saved successfully to \(entityName)")
				} catch {
					print("❌ Failed to save maker sounds: \(error)")
				}
			}
		}
	}

	func deleteSound(setName: String, index: Int) {
		if let setSounds = makerSounds[setName] {
			if index < setSounds.count {
				insertSound(
					SoundModel(
						name: "",
						text: "",
						device: .dv14,
						volume: 0.0
					),
					into: setName,
					at: index
				)

				saveMakerSounds()
			}
		}

		updateMIDIPositionResolver()
	}

	/// Registers the MIDI position resolver for the current Maker bank/set.
	/// Called whenever sounds load, change, or the user switches banks.
	private func updateMIDIPositionResolver() {
		MIDIMapper.shared.trackNameForPosition = { position in
			guard position >= 1,
				  let sounds = makerSounds[makerSelectedSet],
				  position <= sounds.count else { return nil }
			return sounds[position - 1].name
		}
		// iPad has 20 grid positions, iPhone has 16.
		MIDIMapper.shared.maxPositions = isiPad ? 20 : 16
	}

	func cleanEntity(_ entityName: String, context: NSManagedObjectContext) {
		let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)

		do {
			let objects = try context.fetch(fetchRequest)
			for case let object as NSManagedObject in objects {
				context.delete(object)
			}

			try context.save()
			print("✅ Entity \(entityName) cleaned manually.")
		} catch {
			print("❌ Failed to manually clean entity \(entityName): \(error)")
		}
	}
	// .CORE DATA

	var body: some View {
		VStack(spacing: 5) {
			BlockTitle(text: "Maker Pads")

			GeometryReader { geometry in
				let screenWidth = geometry.size.width

				let padSizeiPhone: CGFloat = (screenWidth - 20) / 3
				let padSizeiPad: CGFloat = (screenWidth - 60) / 4
				let padSize: CGFloat = isiPad ? padSizeiPad : padSizeiPhone

				let cols = isiPad ? 4 : 3
				let gridSpacing: CGFloat = isiPad ? 20 : 10

				let totalPads: Int = isiPad ? 20 : 15

				LazyVGrid(
					columns: Array(
						repeating: GridItem(
							.flexible(),
							spacing: gridSpacing // Horizontal
						),
						count: cols
					),
					spacing: gridSpacing // Vertical
				) {
					ForEach(0..<totalPads, id: \.self) { index in
						if makerSounds[makerSelectedSet] != nil {
							let setSounds = makerSounds[makerSelectedSet]

							// With sound
							if setSounds?.indices.contains(index) == true,
							   let sound = setSounds?[index], !sound.name.isEmpty {
								let device = DeviceModel(rawValue: sound.device.rawValue) ?? .dv14
								let padIndex = index < 9 ? "0\(index+1)" : "\(index+1)"
								
								ZStack {
									if sound.name == "dv14_counter" {
										PadCounter(
											padIndex: padIndex,
											padSize: padSize,
											padVolume: .constant(1.1)
										)
										.id(device)
									} else if sound.name == "dv9_counter" {
										PadCounter(
											trackName: "dv9_counter",
											padIndex: padIndex,
											padSize: padSize,
											padDevice: .dv14,
											padVolume: .constant(1.0)
										)
										.id(device)
									} else if sound.name == "dv55_counter" {
										PadCounter(
											padIndex: padIndex,
											padSize: padSize,
											padDevice: .dv55,
											padVolume: .constant(0.89)
										)
										.id(device)
									} else if sound.name == "dvj_counter" {
										PadCounter(
											padIndex: padIndex,
											padSize: padSize,
											padDevice: .dvj,
											padVolume: .constant(0.975)
										)
										.id(device)
									} else if sound.name == "dvcl_counter" {
										PadCounter(
											padIndex: padIndex,
											padSize: padSize,
											padDevice: .dvcl,
											padVolume: .constant(0.9)
										)
										.id(device)
									} else if sound.name == "dvcz_counter" {
										PadCounter(
											padIndex: padIndex,
											padSize: padSize,
											padDevice: .dvcz,
											padVolume: .constant(1.0)
										)
										.id(device)
									} else {
										PadMaker(
											trackName: sound.name,
											padText: sound.text,
											padIndex: padIndex,
											padDevice: device,
											padVolume: Float(sound.volume),
											padSize: padSize
										)
										.id(device)
									}
									
									if isEditing {
										DeletePadView()
											.simultaneousGesture(
												DragGesture(minimumDistance: 0)
													.onChanged { _ in
														deleteSound(
															setName: makerSelectedSet,
															index: index
														)
													}
											)
									}
								}
							// .With sound

							// No sound
							} else {
								ZStack {
									PadEmpty(
										padSize: padSize,
										index: index + 1
									)
								}
								.simultaneousGesture(
									DragGesture(minimumDistance: 0)
										.onChanged { _ in
											selectedIndex = index
											makerAddSound = true
										}
								)
							}
							// .No sound
						}
					}
				}
			}
			// .Geometry
		}
		.padding(.horizontal, isiPad ? 0 : 10)
		.sheet(isPresented: $makerAddSound, content: {
			MakerAddView(
				isPresented: $makerAddSound,
				selectedSound: $selectedSound,
				selectedPad: $selectedIndex,
				selectedBank: makerSelectedSet,
				selectedTab: $selectedMakerTab
			)
			.presentationDetents([.large])
		})
		.onAppear() {
			guard !hasLoadedMakerSounds else { return }
			hasLoadedMakerSounds = true
			loadMakerSounds()
			updateMIDIPositionResolver()

			// Wire up MIDI set switching for Maker.
			setupMIDIDeviceSwitching()
		}
		.onChange(of: makerAddSound) { isPresented in
			if !isPresented {
				let tracks = makerSounds[makerSelectedSet] ?? []
				AudioKitPlayerPool.shared.prewarm(
					tracks: tracks.map {
						(
							name: $0.name,
							volume: Float($0.volume)
						)
					}
				)
			}
		}
		.onChange(of: selectedSound) { _ in
			guard !selectedSound.name.isEmpty else { return }

			insertSound(
				selectedSound,
				into: makerSelectedSet,
				at: selectedIndex
			)

			makerAddSound = false

			// Reset so re-adding the same sound triggers this observer again.
			selectedSound = SoundModel(
				name: "", text: "", device: .dv14, volume: 1.0
			)

			saveMakerSounds()
		}
		.onChange(of: makerSelectedSet) { _ in
			updateMIDIPositionResolver()
		}
		// VStack
	}

	/// Wire up MIDI closures so a connected controller can switch Maker banks.
	/// Bank letters: A E B F C G D H (8 banks → Sets 1–8)
	private func setupMIDIDeviceSwitching() {
		let makerBanks: [String] = ["A", "E", "B", "F", "C", "G", "D", "H"]

		MIDIMapper.shared.onNextSet = {
			guard !makerBanks.isEmpty else { return }
			let currentSetNum = Int(makerSelectedSet.replacingOccurrences(of: "Set ", with: "")) ?? 1
			let currentPos = max(0, min(makerBanks.count - 1, currentSetNum - 1))
			let nextPos = (currentPos + 1) % makerBanks.count
			makerSelectedSet = "Set \(nextPos + 1)"
		}

		MIDIMapper.shared.onPreviousSet = {
			guard !makerBanks.isEmpty else { return }
			let currentSetNum = Int(makerSelectedSet.replacingOccurrences(of: "Set ", with: "")) ?? 1
			let currentPos = max(0, min(makerBanks.count - 1, currentSetNum - 1))
			let prevPos = (currentPos - 1 + makerBanks.count) % makerBanks.count
			makerSelectedSet = "Set \(prevPos + 1)"
		}
	}
}
