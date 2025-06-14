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
		fileNameBySet: DEVICE_SETS_FILES_ENUM = .dd14_t_data_sets,
		device: DeviceModel = .dd14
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
		
		/*
		// 1. File location check
		guard let url = Bundle.main.url(
			forResource: self.fileNameByDevice.rawValue,
			withExtension: "json"
		) else {
			print("File \(self.fileNameByDevice.rawValue).json not found in bundle")
			return []
		}
		
		// 2. Data loading check
		guard let data = try? Data(contentsOf: url) else {
			print("Failed to load data from \(url)")
			return []
		}
		
		// 3. Debug Print Raw Data
		// print("✅ Raw JSON Data:\n\(String(data: data, encoding: .utf8) ?? "INVALID DATA")")
		
		do {
			let decodedSounds = try JSONDecoder().decode([SoundModel].self, from: data)
			self.soundsByDevice = decodedSounds
			return []
			//print("✅ Successfully decoded \(decodedSounds.count) sounds")
		} catch {
			print("⛔ Decoding failed: \(error)")
			print("Underlying error: \(String(describing: error as? DecodingError))")
			return []
		}
		*/
	}
	
	func loadSets(filename: DEVICE_SETS_FILES_ENUM = .dd14_data_sets) -> [String: [SoundModel]] {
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
