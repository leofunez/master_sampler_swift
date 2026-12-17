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

	private var borderStyle: StrokeStyle {
		StrokeStyle(
			lineWidth: !isBound ? 1 : 0.5,
			dash: !isBound ? [4, 4] : []
		)
	}

	private var ledState: LED_STATUS_ENUM {
		if (!isBound && isLearnMode && !learnState.isLearningRepeat) {
			return .empty
		} else if (isBound) {
			return .binded
		} else if (learnState.isLearningRepeat) {
			return .waiting
		} else {
			return .off
		}
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 8) {
			HStack {
				CText(
					text: "MIDI → Repeat Note",
					size: isiPad ? 12 : 11,
					color: AppColors.WHITE
				)

				Spacer()

				Button(action: { showRepeatClearAlert = true }) {
					HStack(spacing: 4) {
						Image(systemName: "xmark")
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
			
			HStack(alignment: .center, spacing: 10) {
				// Loop
				Button(
					action: {
						guard isLearnMode else {
							return
						};

						learnState.toggleRepeatLearning()
					}
				) {
					HStack(spacing: 6) {
						LedPill(state: ledState)
						
						if !isBound && isLearnMode && !learnState.isLearningRepeat {
							CText(
								text: "tap to add",
								size: isiPad ? 10 : 9,
								color: AppColors.WHITE
							)
						} else {
							CText(
								text: learnState.isLearningRepeat ? "Listening…" : "Loop Pad",
								size: isiPad ? 10 : 9,
								color: AppColors.WHITE
							)
						}
						
						if let note = boundNote {
							CText(
								text: "[\(note)]",
								size: 8,
								color: AppColors.WHITE.opacity(0.3)
							)
						}
					}
					.frame(maxWidth: .infinity)
					.padding(.vertical, 14)
					.background(
						AppColors.GRAY.opacity(0.15)
					)
					.cornerRadius(6)
					.overlay(
						RoundedRectangle(cornerRadius: 4)
							.stroke(
								AppColors.GRAY.opacity(
									(!isBound && isLearnMode && !learnState.isLearningRepeat) ? 0.8 : 0.4
								),
								style: borderStyle
							)
					)
				}
				.buttonStyle(.plain)
				// .Loop
				
				// Level
				Button(
					action: {
						guard isLearnMode else {
							return
						};

						learnState.toggleRepeatLearning()
					}
				) {
					HStack(spacing: 6) {
						LedPill(state: ledState)
						
						if !isBound && isLearnMode && !learnState.isLearningRepeat {
							CText(
								text: "tap to add",
								size: isiPad ? 10 : 9,
								color: AppColors.WHITE
							)
						} else {
							CText(
								text: learnState.isLearningRepeat ? "Listening…" : "Loop Level",
								size: isiPad ? 10 : 9,
								color: AppColors.WHITE
							)
						}
						
						if let note = boundNote {
							CText(
								text: "[\(note)]",
								size: 8,
								color: AppColors.WHITE.opacity(0.3)
							)
						}
					}
					.frame(maxWidth: .infinity)
					.padding(.vertical, 14)
					.background(
						AppColors.GRAY.opacity(0.15)
					)
					.cornerRadius(6)
					.overlay(
						RoundedRectangle(cornerRadius: 4)
							.stroke(
								AppColors.GRAY.opacity(
									(!isBound && isLearnMode && !learnState.isLearningRepeat) ? 0.8 : 0.4
								),
								style: borderStyle
							)
					)
				}
				.buttonStyle(.plain)
				// .Level
			}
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
