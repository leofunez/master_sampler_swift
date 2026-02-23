//
//  AudioKitPool.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 8/07/25.
//

import Foundation
import UIKit

final class AudioKitPlayerPool {
	static let shared = AudioKitPlayerPool()
	
	private var players: [String: AudioKitPlayer] = [:]
	private var usageTimestamps: [String: Date] = [:]
	private let maxPlayers = 60
	
	private init() {}
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	func player(for trackName: String, volume: Float) -> AudioKitPlayer {
		if let player = players[trackName] {
			//player.volume = volume
			usageTimestamps[trackName] = Date()
			return player
		}
		
		// Auto-evict least recently used if exceeding cap
		if players.count >= (isTablet ? 120 : maxPlayers) {
			evictLeastRecentlyUsed()
		}
		
		let newPlayer = AudioKitPlayer(trackName: trackName, volume: volume)
		players[trackName] = newPlayer
		usageTimestamps[trackName] = Date()
		return newPlayer
	}
	
	private func evictLeastRecentlyUsed() {
		guard let oldest = usageTimestamps.min(by: { $0.value < $1.value }) else { return }
		let key = oldest.key
		players[key]?.destroy()
		players.removeValue(forKey: key)
		usageTimestamps.removeValue(forKey: key)
		print("🧹 Evicted player: \(key)")
	}
	
	func clearAll() {
		players.values.forEach { $0.destroy() }
		players.removeAll()
		usageTimestamps.removeAll()
		print("🧽 Player pool cleared.")
	}
}
