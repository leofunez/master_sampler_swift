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

	init(
		fileNameBySet: DEVICE_SETS_FILES_ENUM = .dv14_t_data_sets,
		device: DeviceModel = .dv14
	) {
		self.fileNameBySet = fileNameBySet
		self.device = device
	}
	
	func loadAllSounds() -> [String: [SoundModel]] {
		var allSounds: [String: [SoundModel]] = [:]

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
		
		do {
			let data = try Data(contentsOf: url)
			let decodedSounds = try JSONDecoder().decode([String: [SoundModel]].self, from: data)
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
