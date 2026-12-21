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

	// Loop Level mirrors the Loop Pad LED/border logic against its own
	// binding and pending-learn target.
	private var levelBorderStyle: StrokeStyle {
		StrokeStyle(
			lineWidth: !isLevelBound ? 1 : 0.5,
			dash: !isLevelBound ? [4, 4] : []
		)
	}

	private var levelLedState: LED_STATUS_ENUM {
		if (!isLevelBound && isLearnMode && !learnState.pendingLevel) {
			return .empty
		} else if (isLevelBound) {
			return .binded
		} else if (learnState.pendingLevel) {
			return .waiting
		} else {
			return .off
		}
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 8) {
			HStack {
				CText(
					text: "→ Repeat Note",
					size: isiPad ? 12 : 11,
					color: AppColors.WHITE
				)

				Spacer()
				
				if isBound || isLevelBound {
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
							MIDIControlMap.shared.removeRepeatLevelBindings()
						}
					} message: {
						Text("This will remove the MIDI note bindings for repeat toggle and repeat level.")
							.font(.custom("KodeMono-Bold", size: isiPad ? 10 : 9))
							.foregroundColor(AppColors.GRAY_LIGHTER)
					}
				}
			}
			.padding(.bottom, 5)
			
			HStack(alignment: .center, spacing: 8) {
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
						AppColors.GRAY.opacity(learnState.isLearningRepeat ? 0.35 : 0.25)
					)
					.cornerRadius(6)
					.overlay(
						RoundedRectangle(cornerRadius: 4)
							.stroke(
								AppColors.GRAY.opacity(
									(!isBound && isLearnMode && !learnState.isLearningRepeat) ? 0.9 : 0.5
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

						learnState.toggleLevelLearning()
					}
				) {
					HStack(spacing: 6) {
						LedPill(state: levelLedState)

						if !isLevelBound && isLearnMode && !learnState.pendingLevel {
							CText(
								text: "tap to add",
								size: isiPad ? 10 : 9,
								color: AppColors.WHITE
							)
						} else {
							CText(
								text: learnState.pendingLevel ? "Listening…" : "Loop Level",
								size: isiPad ? 10 : 9,
								color: AppColors.WHITE
							)
						}

						if let note = levelBoundNote {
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
						AppColors.GRAY.opacity(learnState.isLearningRepeat ? 0.35 : 0.25)
					)
					.cornerRadius(6)
					.overlay(
						RoundedRectangle(cornerRadius: 4)
							.stroke(
								AppColors.GRAY.opacity(
									(!isLevelBound && isLearnMode && !learnState.pendingLevel) ? 0.9 : 0.5
								),
								style: levelBorderStyle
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

	private var isBound: Bool {
		boundNote != nil
	}

	private var levelBoundNote: UInt8? {
		MIDIControlMap.shared.bindings.compactMap { binding -> UInt8? in
			if case .cycleRepeatLevel = binding.action { return binding.midiNote }
			return nil
		}.first
	}

	private var isLevelBound: Bool {
		levelBoundNote != nil
	}

}
