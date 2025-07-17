//
//  SoundModel.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 10/04/25.
//

import Foundation
//import SwiftData

struct SoundModel: Codable, Hashable {
	let id = UUID()
	let name: String
	let text: String
	let device: DeviceModel
	let volume: Float
	
	// Map JSON keys to properties
	enum CodingKeys: String, CodingKey {
		case name, text, device, volume
	}
}
