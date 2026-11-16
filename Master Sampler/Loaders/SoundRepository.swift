//
//  SoundRepository.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 15/11/26.
//

import Foundation

/// Single source of truth for all built-in sound data.
///
/// Loads every `data_<device>.json` file exactly once at launch and stores
/// them in a nested dictionary: `[DeviceModel: [soundName: SoundModel]]`.
///
/// All pad views look up `text` and `volume` through this repository instead
/// of hardcoding them, so the JSON files are the only place that needs to
/// change when a sound's volume or label is updated.
final class SoundRepository {
	static let shared = SoundRepository()

	/// device → [sound name → full sound model]
	private let soundsByDevice: [DeviceModel: [String: SoundModel]]

	private init() {
		var result: [DeviceModel: [String: SoundModel]] = [:]

		for device in DeviceModel.allCases where device != .maker {
			guard let fileName = Self.deviceDataFileName(device) else {
				print("SoundRepository: no data file mapping for device \(device.rawValue)")
				continue
			}

			guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
				print("SoundRepository: \(fileName).json not found in bundle")
				continue
			}

			do {
				let data = try Data(contentsOf: url)
				let decoded = try JSONDecoder().decode([SoundModel].self, from: data)
				let dict = Dictionary(uniqueKeysWithValues: decoded.map { ($0.name, $0) })
				result[device] = dict
			} catch {
				print("SoundRepository: failed to decode \(fileName).json — \(error)")
			}
		}

		self.soundsByDevice = result
	}

	/// Returns the full `SoundModel` for a given device and sound name, or `nil` if not found.
	func sound(for device: DeviceModel, name: String) -> SoundModel? {
		soundsByDevice[device]?[name]
	}

	/// Returns just the `volume` for a given device and sound name.
	func volume(for device: DeviceModel, name: String) -> Float {
		sound(for: device, name: name)?.volume ?? 1.0
	}

	/// Returns just the `text` (pad label) for a given device and sound name.
	func text(for device: DeviceModel, name: String) -> String {
		sound(for: device, name: name)?.text ?? name
	}

	/// Maps a `DeviceModel` to its bundled JSON file name (without extension).
	private static func deviceDataFileName(_ device: DeviceModel) -> String? {
		switch device {
		case .dv14:  return "data_dv14"
		case .dv5:   return "data_dv5"
		case .dv55:  return "data_dv55"
		case .dvj:   return "data_dvj"
		case .dv21:  return "data_dv21"
		case .dvcl:  return "data_dvcl"
		case .dvcz:  return "data_dvcz"
		case .maker: return nil
		}
	}
}
