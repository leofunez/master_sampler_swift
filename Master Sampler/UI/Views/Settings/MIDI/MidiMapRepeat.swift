//
//  MidiMapRepeat.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/12/26.
//

import SwiftUI
import CoreMIDI

/// Maps a MIDI note to toggle note repeat on/off.
struct MidiMapRepeat: View {

	let isiPad: Bool

	@ObservedObject private var controlMap = MIDIControlMap.shared

	/// Whether learn mode is active (waiting for a MIDI note).
	@State private var isLearning = false
	@State private var showRepeatClearAlert = false

	var body: some View {
		VStack(alignment: .leading, spacing: 8) {
			HStack {
				CText(
					text: "MIDI → Repeat",
					size: isiPad ? 12 : 11,
					color: AppColors.WHITE
				)

				Spacer()

				Button(action: { showRepeatClearAlert = true }) {
					HStack(spacing: 4) {
						Image(systemName: "trash")
							.font(.system(size: isiPad ? 11 : 10, weight: .bold))
						CText(
							text: "Clear",
							size: isiPad ? 10 : 9,
							color: AppColors.WHITE
						)
					}
				}
				.buttonStyle(.plain)
				.alert("Clear repeat binding?", isPresented: $showRepeatClearAlert) {
					Button("Cancel", role: .cancel) { }
					Button("Clear Repeat", role: .destructive) {
						MIDIControlMap.shared.removeRepeatBindings()
					}
				} message: {
					CText(
						text: "This will remove the MIDI note binding for repeat toggle.",
						size: isiPad ? 10 : 9,
						color: AppColors.GRAY_LIGHTER
					)
				}
			}
			.padding(.bottom, 5)

			Button(action: {
				isLearning.toggle()
			}) {
				HStack(spacing: 6) {
					CText(
						text: isLearning ? "LISTENING…" : "REPEAT",
						size: isiPad ? 10 : 9,
						color: isLearning ? AppColors.MINI_GREEN_ON : AppColors.WHITE
					)
					if let note = boundNote {
						CText(
							text: "[\(note)]",
							size: 8,
							color: AppColors.GRAY_LIGHTER
						)
					} else if !isLearning {
						CText(
							text: "tap to add",
							size: 7,
							color: AppColors.GRAY_LIGHTER.opacity(0.6)
						)
					}
				}
				.frame(maxWidth: .infinity)
				.padding(.vertical, 14)
				.background(
					isLearning
						? AppColors.MINI_GREEN_ON.opacity(0.35)
						: (isBound ? AppColors.MINI_GREEN_ON.opacity(0.15) : Color.black)
				)
				.cornerRadius(6)
				.overlay(
					RoundedRectangle(cornerRadius: 6)
						.stroke(
							isLearning ? AppColors.MINI_GREEN_ON : (isBound ? AppColors.MINI_GREEN_ON.opacity(0.4) : Color.clear),
							lineWidth: isLearning ? 1.5 : (isBound ? 0.5 : 0)
						)
				)
			}
			.buttonStyle(.plain)
		}
		.onAppear {
			let previousHandler = MIDIManager.shared.onMIDIMessage
			MIDIManager.shared.onMIDIMessage = { status, note, velocity in
				if isLearning {
					let command = status & 0xF0
					if command == 0x90, velocity > 0 { // Note On
						let binding = MIDIBinding(
							midiNote: note,
							action: .toggleRepeat
						)
						MIDIControlMap.shared.set(binding)
						print("🎹 MIDI Learn: note \(note) → Toggle Repeat")
						isLearning = false
					} else {
						previousHandler?(status, note, velocity)
					}
				} else {
					previousHandler?(status, note, velocity)
				}
			}
		}
	}

	/// Returns the bound MIDI note for repeat toggle, or nil if none.
	private var boundNote: UInt8? {
		return MIDIControlMap.shared.bindings
			.compactMap { binding -> UInt8? in
				if case .toggleRepeat = binding.action {
					return binding.midiNote
				}
				return nil
			}
			.first
		}

	/// Whether repeat is currently bound to a MIDI note.
	private var isBound: Bool {
		return boundNote != nil
	}
}
