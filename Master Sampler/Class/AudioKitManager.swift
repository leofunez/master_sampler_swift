//
//  AudioKitManager.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 6/07/25.
//

import AudioKit

final class AudioKitEngineManager {
	static let shared = AudioKitEngineManager()

	private let engine = AudioEngine()
	private let mainMixer = Mixer()

	private init() {
		_ = AudioKitAudioSessionManager.shared
		engine.output = mainMixer
		do {
			try engine.start()
			print("🎧 AudioKit engine started.")
		} catch {
			print("❌ Engine failed to start: \(error)")
		}
	}

	func connect(node: Node) {
		mainMixer.addInput(node)
	}

	func disconnect(node: Node) {
		mainMixer.removeInput(node)
	}
}
