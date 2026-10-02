//
//  MakerView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 4/05/25.
//

import SwiftUI
import CoreData

struct EmptyPadView: View {
	var padSize: CGFloat = 0
	var index: Int = 1

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	var body: some View {
		HStack {
			CText(
				text: "Pad \(index)",
				size: isTablet ? 12 : 10,
				color: AppColors.GRAY_LIGHT,
				weight: .bold
			)
		}
		.frame(minWidth: padSize, minHeight: padSize)
		.background(
			RoundedRectangle(cornerRadius: 6)
				.fill(AppColors.DARK)
		)
		.overlay(
			RoundedRectangle(cornerRadius: 6)
				.stroke(
					AppColors.GRAY_LIGHT,
					lineWidth: 2
				)
		)
	}
}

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

	@State private var selectedSound: SoundModel = SoundModel(
		name: "", text: "", device: .dv14, volume: 1.0
	)
	@State private var selectedIndex: Int = 0
	@State private var makerAddSound: Bool = false
	@State private var makerSounds: [String: [SoundModel]] = {
		let emptySound = SoundModel(name: "", text: "", device: .dv14, volume: 0.0)

		// Set 15 pads for iPhone and 20 for iPad
		let totalPads: Int = UIDevice.current.userInterfaceIdiom == .pad ? 20 : 15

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
			if index <= setSounds.count {
				setSounds.insert(sound, at: index)
				setSounds.remove(at: index+1)
			} else {
				// Optional: append if index is out of bounds
				setSounds.append(sound)
			}
			// Re-assign to trigger UI update
			makerSounds[setName] = setSounds
		}
	}
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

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
		let entityName = "MakerBanksEnt"

		guard let entity = NSEntityDescription.insertNewObject(
			forEntityName: entityName, into: viewContext
		) as? NSManagedObject else {
			print("❌ Failed to create entity \(entityName)")
			return
		}

		do {
			let encoded = try JSONEncoder().encode(makerSounds)
			entity.setValue(encoded, forKey: "sounds")
			try viewContext.save()
			print("✅ Maker sounds saved successfully to \(entityName)")
		} catch {
			print("❌ Failed to save maker sounds to \(entityName): \(error)")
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
			BlockTitle(text: "Custom Sampler")

			GeometryReader { geometry in
				let screenWidth = geometry.size.width
				let cols = isTablet ? 4 : 3
				let padSize: CGFloat = screenWidth / CGFloat(cols)
				let gridSpacing: CGFloat = isTablet ? 20 : 10
				let totalPads: Int = isTablet ? 20 : 15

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
						Button(action: {
							// This opens the AddView when delete sound pad is pressed
							// makerAddSound.toggle()
						}, label: {
							// If pad has a sound
							if makerSounds[makerSelectedSet] != nil {
								let setSounds = makerSounds[makerSelectedSet]

								if setSounds?.indices.contains(index) == true,
								let sound = setSounds?[index], !sound.name.isEmpty {
									let device = DeviceModel(rawValue: sound.device.rawValue)
									ZStack {
										if sound.name == "dv14_counter" {
											PadCounter(
												padSize: padSize
											)
											.id(device)
										} else if sound.name == "dv9_counter" {
											PadCounter(
												trackName: "dv9_counter",
												padSize: padSize,
												padDevice: .dv14,
												padVolume: Float(sound.volume)
											)
											.id(device)
										} else if sound.name == "dv55_counter" {
											PadCounter(
												padSize: padSize,
												padDevice: .dv55,
												padVolume: Float(sound.volume)
											)
											.id(device)
										} else if sound.name == "dvj_counter" {
											PadCounter(
												padSize: padSize,
												padDevice: .dvj,
												padVolume: Float(sound.volume)
											)
											.id(device)
										} else if sound.name == "dvcl_counter" {
											PadCounter(
												padSize: padSize,
												padDevice: .dvcl,
												padVolume: Float(sound.volume)
											)
											.id(device)
										} else {
											PadMaker(
												trackName: sound.name,
												padText: sound.text,
												padDevice: device!,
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
								// If pad hasn't a sound
								} else {
									ZStack {
										EmptyPadView(
											padSize: padSize - (isTablet ? 15 : 10),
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
							}
						})
					}
				}
			}
			.background(
				resolveBackgroundColor(backgroundState.background)
			)
			// .Geometry
		}
		.padding(.horizontal, isTablet ? 0 : 10)
		.sheet(isPresented: $makerAddSound, content: {
			MakerAddView(
				isPresented: $makerAddSound,
				selectedSound: $selectedSound,
				selectedPad: $selectedIndex,
				selectedBank: makerSelectedSet
			)
			.presentationDetents([.large])
		})
		.onAppear() {
			loadMakerSounds()
			//printMakerBanksDB()
			//cleanEntity("MakerBanksEnt", context: viewContext)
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
