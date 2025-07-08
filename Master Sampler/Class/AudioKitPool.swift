//
//  AudioKitPool.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 8/07/25.
//

import Foundation

final class AudioKitPlayerPool {
	static let shared = AudioKitPlayerPool()
	
	private var players: [String: AudioKitPlayer] = [:]
	
	private init() {}
	
	func player(for trackName: String, volume: Float) -> AudioKitPlayer {
		// Reuse if already exists
		if let existing = players[trackName] {
			existing.volume = volume
			return existing
		}
		
		// Create new if not found
		let newPlayer = AudioKitPlayer(trackName: trackName, volume: volume)
		players[trackName] = newPlayer
		return newPlayer
	}
}
