//
//  AudioKitPlayer.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 6/07/25.
//

import AudioKit
import AVFoundation

final class AudioKitPlayer {
	private let sampler = AppleSampler()
	private var noteRepeatTimer: Timer?
	
	private(set) var trackName: String = ""
	private(set) var isLoaded: Bool = false
	
	// Per-sound base from JSON/pad, vs. effective after master multiplier.
	// `volume` is what `play()` uses (via cachedVelocity): base * master.
	var baseVolume: Float = 0.5
	var volume: Float = 0.5
	
	// Last master value applied, kept so a per-track volume change can
	// recompute the effective volume without the pool re-sending it.
	private var masterVolume: Float = 1.0
	
	var noteRepeatInterval: TimeInterval = 0.055
	
	private static let neutralSamplerVolume: AUValue = 0.999
	
	// Pre-computed MIDI velocity — updated only when volume changes,
	// never recomputed on the tap path.
	private var cachedVelocity: UInt8 = 64
	
	init() {
		AudioKitAudioSessionManager.shared // Configure session once
		AudioKitEngineManager.shared.connect(node: sampler)
		sampler.volume = Self.neutralSamplerVolume
	}
	
	func reload(trackName: String, volume: Float, masterVolume: Float = 1.0) -> Bool {
		stopNoteRepeat()
		
		self.trackName = trackName
		self.baseVolume = volume
		self.masterVolume = Self.clamp(masterVolume)
		recomputeEffectiveVolume()
		
		do {
			try sampler.loadAudioFile(loadAudioFile(named: trackName))
			sampler.volume = Self.neutralSamplerVolume
			primeAfterLoad()
			isLoaded = true
			return true
		} catch {
			print("❌ Failed to load \(trackName): \(error)")
			isLoaded = false
			return false
		}
	}
	
	/// Per-track volume (from the .json). Called by the pool on every hit,
	/// so it early-returns when nothing changed — just a float compare on
	/// the tap path in the common case.
	func applyTrackVolume(_ volume: Float) {
		guard volume != baseVolume else { return }
		baseVolume = volume
		recomputeEffectiveVolume()
	}
	
	/// Master multiplier from VolumeState, pushed by the pool to every voice.
	func applyMaster(_ master: Float) {
		masterVolume = Self.clamp(master)
		recomputeEffectiveVolume()
	}
	
	private func recomputeEffectiveVolume() {
		volume = baseVolume * masterVolume
		cachedVelocity = Self.computeVelocity(volume)
	}
	
	private func loadAudioFile(named name: String) throws -> AVAudioFile {
		guard let url = Bundle.main.url(forResource: name, withExtension: "wav") else {
			print("⚠️ Missing file: \(name).wav — play will be silent for this track")
			throw NSError(
				domain: "AudioKitPlayer",
				code: -1,
				userInfo: [NSLocalizedDescriptionKey: "Missing audio file: \(name).wav"]
			)
		}
		return try AVAudioFile(forReading: url)
	}
	
	private func primeAfterLoad() {
		do {
			try sampler.play(noteNumber: 60, velocity: 1, channel: 0)
			try sampler.stop(noteNumber: 60, channel: 0)
		} catch {
			// Best-effort: if priming itself fails, the real play() call
			// is simply left subject to the original quirk — not fatal.
		}
	}
	
	private static func clamp(_ value: Float) -> Float {
		min(max(value, 0), 1)
	}
	
	private static func computeVelocity(_ vol: Float) -> UInt8 {
		let clamped = clamp(vol)
		return UInt8(max(1, (clamped * 127).rounded()))
	}
	
	// Hot path: one sampler call, no allocation, no recomputation.
	// Stop any currently playing note first so a shared player (same track
	// name on two pads) never layers/doubles — pad A won't re-trigger just
	// because pad B is pressed. This also gives clean retrigger on rapid taps.
	func play() {
		guard isLoaded else {
			print("🔇 Play blocked: \(trackName) not loaded")
			return
		}
		
		do {
			try sampler.stop(noteNumber: 60, channel: 0)
			try sampler.play(noteNumber: 60, velocity: cachedVelocity, channel: 0)
		} catch {
			print("🔇 Play failed: \(trackName) — \(error.localizedDescription)")
			// Retry once: reload the audio file and play again
			if reload(trackName: trackName, volume: baseVolume, masterVolume: masterVolume) {
				do {
					try sampler.stop(noteNumber: 60, channel: 0)
					try sampler.play(noteNumber: 60, velocity: cachedVelocity, channel: 0)
				} catch {
					print("🔇 Play retry failed: \(trackName) — \(error.localizedDescription)")
				}
			}
		}
	}

	/// Play with an explicit MIDI velocity (0–127) without mutating
	/// `cachedVelocity`. Used by the MIDI mapper so per-hit velocity from a
	/// controller doesn't race with the touch-based hot path. The velocity is
	/// applied directly; master volume is already factored into the sampler's
	/// base volume via `applyMaster`.
	func play(velocity: UInt8) {
		guard isLoaded else {
			print("🔇 Play blocked: \(trackName) not loaded")
			return
		}

		do {
			try sampler.stop(noteNumber: 60, channel: 0)
			try sampler.play(noteNumber: 60, velocity: velocity, channel: 0)
		} catch {
			print("🔇 Play failed: \(trackName) — \(error.localizedDescription)")
			if reload(trackName: trackName, volume: baseVolume, masterVolume: masterVolume) {
				do {
					try sampler.stop(noteNumber: 60, channel: 0)
					try sampler.play(noteNumber: 60, velocity: velocity, channel: 0)
				} catch {
					print("🔇 Play retry failed: \(trackName) — \(error.localizedDescription)")
				}
			}
		}
	}
	
	func startNoteRepeat(interval: TimeInterval? = nil) {
		stopNoteRepeat()
		
		let interval = interval ?? noteRepeatInterval
		let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
			self?.play()
		}
		
		RunLoop.current.add(timer, forMode: .common)
		
		noteRepeatTimer = timer
	}
	
	func stopNoteRepeat() {
		noteRepeatTimer?.invalidate()
		noteRepeatTimer = nil
	}
	
	func stopNote() {
		do {
			try sampler.stop(noteNumber: 60, channel: 0)
		} catch {
			// Best-effort release of a one-shot keep-alive voice.
		}
	}
	
	func destroy() {
		stopNoteRepeat()
		AudioKitEngineManager.shared.disconnect(node: sampler)
	}
}
