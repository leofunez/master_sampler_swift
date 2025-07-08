//
//  AudioKitManager.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 6/07/25.
//

import AudioKit

class AudioEngineManager {
	static let shared = AudioEngineManager()
	let engine = AudioEngine()
	let mixer = Mixer()
	
	private init() {
		engine.output = mixer
		do {
			try engine.start()
			print("🎧 AudioKit engine started")
		} catch {
			print("❌ Engine start failed: \(error)")
		}
	}
	
	func add(node: Node) {
		mixer.addInput(node)
	}
}
