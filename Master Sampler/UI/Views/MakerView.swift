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
	var makerSelectedSet: String = "Set 1"
	var isEditing: Bool = false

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

	// Gliss state: maps the pad a finger's touch STARTED on (origin) to the
	// cell currently under that finger. Keyed per origin so every finger
	// owns its own entry: two fingers glissing at once can't clobber each
	// other, and the entry is always removed when THAT finger lifts — no
	// matter which pad it ended on. A single global slot went stale whenever
	// a gliss finished on a different pad than it started on, which made the
	// next touch double-play on the slightest jitter.
	@State private var glissLastPlayed: [Int: Int] = [:]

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
	}

	func playMakerSound(_ sound: SoundModel) {
		let player = AudioKitPlayerPool.shared.player(
			for: sound.name,
			volume: sound.volume
		)
		player.play()
	}

	// Pure gliss math: converts a touch location (relative to the origin
	// pad's top-left corner) into the index of the pad being entered, or
	// nil when the location falls outside the grid. pitch is the pad size
	// plus the grid spacing, which matches LazyVGrid's column/row stride
	// exactly (columns are laid out at (width - spacing) / count, the same
	// value as padSize). Kept static and side-effect free so the geometry
	// can be reasoned about — and unit-tested — on its own.
	static func glissTargetIndex(
		location: CGPoint,
		originIndex: Int,
		pitch: CGFloat,
		cols: Int,
		totalPads: Int
	) -> Int? {
		guard pitch > 0, cols > 0, totalPads > 0 else { return nil }
		let rows = (totalPads + cols - 1) / cols
		let originCol = originIndex % cols
		let originRow = originIndex / cols
		let targetCol = originCol + Int(floor(location.x / pitch))
		let targetRow = originRow + Int(floor(location.y / pitch))
		guard targetCol >= 0, targetCol < cols,
			  targetRow >= 0, targetRow < rows else { return nil }
		let target = targetRow * cols + targetCol
		guard target >= 0, target < totalPads else { return nil }
		return target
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
											padVolume: .constant(1.0)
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
											padSize: padSize,
											// Gliss
											onTouchBegan: {
												// Unconditional, per-origin claim: this
												// finger's touch started HERE, so it owns
												// its own entry. Never touches the entries
												// of other fingers — no clobbering.
												glissLastPlayed[index] = index
											},
											onGlissEnded: {
												// Remove only this origin's entry — no
												// matter which pad the finger glissed to —
												// so the next touch always starts from
												// clean state.
												glissLastPlayed.removeValue(forKey: index)
											},
											onMoved: { location in
												// Gliss: the finger slid off this pad onto
												// another one — play the pad being entered.
												guard !isEditing, !makerAddSound else { return }

												let pitch = padSize + gridSpacing
												let target = Self.glissTargetIndex(
													location: location,
													originIndex: index,
													pitch: pitch,
													cols: cols,
													totalPads: totalPads
												)

												// The cell currently under the finger
												// (-1 = off-grid). Track cell CHANGES so
												// resting on one pad never double-triggers
												// it, while re-entering a pad after crossing
												// another cell (or the grid edge) sounds it
												// again — like a real gliss.
												let cell = target ?? -1
												guard cell != (glissLastPlayed[index] ?? index) else { return }
												glissLastPlayed[index] = cell

												// Finger went off-grid — nothing to play.
												guard let target else { return }

												// Origin pad: this finger is still holding
												// it. It already sounded on touch-down (and
												// loops in repeat mode) — never re-trigger.
												guard target != index else { return }

												guard let setSounds = makerSounds[makerSelectedSet],
													  target < setSounds.count else { return }

												let targetSound = setSounds[target]

												// Only PadMaker cells take part in gliss:
												// PadCounter and PadEmpty stay excluded.
												guard !targetSound.name.isEmpty,
													  !targetSound.name.hasSuffix("_counter") else { return }

												// A pad held by ANOTHER finger must not
												// re-trigger: it already sounded exactly
												// once on its own touch-down (or is looping
												// in repeat mode) until that finger lifts.
												let targetPadIndex = target < 9 ? "0\(target + 1)" : "\(target + 1)"
												guard !HeldPadsState.shared.isHeld(targetPadIndex) else { return }

												playMakerSound(targetSound)
											}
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
			loadMakerSounds()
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
			if !makerAddSound {
				insertSound(
					selectedSound,
					into: makerSelectedSet,
					at: selectedIndex
				)

				makerAddSound = false

				saveMakerSounds()
			}
		}
		// VStack
	}
}
