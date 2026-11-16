//
//  Loader.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 24/04/25.
//
import SwiftUI
import Foundation

class SoundsLoader: ObservableObject {
	@Published var soundsByDevice: [SoundModel] = []
	
	@Published var soundsSets: [String: [SoundModel]] = [:]
	@Published var isLoading = false
	@Published var error: Error?
	
	private let fileNameBySet: DEVICE_SETS_FILES_ENUM
	private let device: DeviceModel

	/// In-memory cache so each bundled JSON file is decoded exactly once per launch.
	/// All public loaders go through this cache; callers on any thread are safe.
	private static let cacheLock = NSLock()
	private static var decodedSets: [String: [String: [SoundModel]]] = [:]
	private static var decodedAllSounds: [String: [SoundModel]]? = nil

	init(
		fileNameBySet: DEVICE_SETS_FILES_ENUM = .dv14_t_data_sets,
		device: DeviceModel = .dv14
	) {
		self.fileNameBySet = fileNameBySet
		self.device = device
	}
	
	func loadAllSounds() -> [String: [SoundModel]] {
		var allSounds: [String: [SoundModel]] = [:]

		// Return cached decode if we already parsed all device files.
		Self.cacheLock.lock()
		if let cached = Self.decodedAllSounds {
			Self.cacheLock.unlock()
			return cached
		}
		Self.cacheLock.unlock()

		DEVICES_FILES_ENUM.allCases.forEach { enumDevice in
			// File location check
			guard let url = Bundle.main.url(
				forResource: enumDevice.rawValue,
				withExtension: "json"
			) else {
				print("File \(enumDevice.rawValue).json not found in bundle")
				return
			}
			
			do {
				let data = try Data(contentsOf: url)
				let decodedSounds = try JSONDecoder().decode(
					[SoundModel].self,
					from: data
				)
				
				let deviceKey = enumDevice.rawValue.replacingOccurrences(of: "data_", with: "")
				if var existing = allSounds[deviceKey] {
					existing.append(contentsOf: decodedSounds)
					allSounds[deviceKey] = existing
				} else {
					allSounds[deviceKey] = decodedSounds
				}
			} catch {
				print("Failed to decode \(enumDevice.rawValue).json")
			}
		}

		Self.cacheLock.lock()
		Self.decodedAllSounds = allSounds
		Self.cacheLock.unlock()

		return allSounds
	}
	
	func loadSets(
		filename: DEVICE_SETS_FILES_ENUM = .dv14_data_sets,
		device: DeviceModel = .dv14
	) -> [String: [SoundModel]] {
		guard let url = Bundle.main.url(
			forResource: filename.rawValue,
			withExtension: "json"
		) else {
			print("File \(filename.rawValue).json not found in bundle")
			return [:]
		}

		// Return cached decode if we already parsed this file for this device.
		let cacheKey = "\(filename.rawValue)|\(device.rawValue)"
		Self.cacheLock.lock()
		if let cached = Self.decodedSets[cacheKey] {
			Self.cacheLock.unlock()
			return cached
		}
		Self.cacheLock.unlock()

		do {
			let data = try Data(contentsOf: url)
			// Sets files now contain name-only arrays: ["set_1": ["dv14_tom_5", ...]]
			let decodedNames = try JSONDecoder().decode([String: [String]].self, from: data)

			// Resolve each name to a full SoundModel via SoundRepository (single source of truth).
			let repo = SoundRepository.shared
			let decodedSounds: [String: [SoundModel]] = decodedNames.mapValues { names in
				names.compactMap { repo.sound(for: device, name: $0) }
			}

			Self.cacheLock.lock()
			Self.decodedSets[cacheKey] = decodedSounds
			Self.cacheLock.unlock()

			soundsSets = decodedSounds
			return decodedSounds
		} catch {
			print("❌ Failed to decode JSON: \(error)")
			return [:]
		}
	}
	
	enum LoadError: Error {
		case fileNotFound
		case decodingFailed
	}
}
