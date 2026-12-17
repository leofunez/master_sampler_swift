//
//  MidiMapRepeat.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/12/26.
//

import SwiftUI
import CoreMIDI

struct MidiMapRepeat: View {

	let isiPad: Bool
	let isLearnMode: Bool

	@ObservedObject private var controlMap = MIDIControlMap.shared
	@ObservedObject private var learnState = MIDILearnState.shared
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
							.font(
								.system(
									size: isiPad ? 11 : 10,
									weight: .bold
								)
							)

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

			Button(action: { guard isLearnMode else { return }; learnState.toggleRepeatLearning() }) {
				HStack(spacing: 6) {
					CText(
						text: learnState.isLearningRepeat ? "LISTENING…" : "LOOP",
						size: isiPad ? 10 : 9,
						color: learnState.isLearningRepeat ? AppColors.MINI_GREEN_ON : AppColors.WHITE
					)

					if let note = boundNote {
						CText(
							text: "[\(note)]",
							size: 8,
							color: AppColors.WHITE.opacity(0.3)
						)
					} else if !learnState.isLearningRepeat {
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
					learnState.isLearningRepeat
					? AppColors.GREEN.opacity(0.5)
					: (
						isBound
						? AppColors.GRAY.opacity(0.15)
						: Color.black.opacity(0.4)
					)
				)
				.cornerRadius(6)
				.overlay(
					RoundedRectangle(cornerRadius: 6).stroke(
						learnState.isLearningRepeat
						? AppColors.GREEN
						: (
							isBound
							? AppColors.GRAY.opacity(0.4)
							: Color.clear
						),
						lineWidth: learnState.isLearningRepeat
						? 1.5
						: (isBound ? 0.5 : 0)
					)
				)
			}
			.buttonStyle(.plain)
		}
	}

	private var boundNote: UInt8? {
		MIDIControlMap.shared.bindings.compactMap { binding -> UInt8? in
			if case .toggleRepeat = binding.action { return binding.midiNote }
			return nil
		}.first
	}

	private var isBound: Bool { boundNote != nil }

}
