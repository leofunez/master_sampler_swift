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
	
	func loadSets(filename: DEVICE_SETS_FILES_ENUM = .dv14_data_sets) -> [String: [SoundModel]] {
		guard let url = Bundle.main.url(
			forResource: filename.rawValue,
			withExtension: "json"
		) else {
			print("File \(self.fileNameBySet.rawValue).json not found in bundle")
			return [:]
		}

		// Return cached decode if we already parsed this file.
		Self.cacheLock.lock()
		if let cached = Self.decodedSets[filename.rawValue] {
			Self.cacheLock.unlock()
			return cached
		}
		Self.cacheLock.unlock()

		do {
			let data = try Data(contentsOf: url)
			let decodedSounds = try JSONDecoder().decode([String: [SoundModel]].self, from: data)

			Self.cacheLock.lock()
			Self.decodedSets[filename.rawValue] = decodedSounds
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
