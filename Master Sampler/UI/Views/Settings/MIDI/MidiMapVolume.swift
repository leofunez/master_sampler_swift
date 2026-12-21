//
//  MidiMapVolume.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 17/12/26.
//

import SwiftUI

struct MidiMapVolume: View {
	let isiPad: Bool
	let isLearnMode: Bool

	@ObservedObject private var controlMap = MIDIControlMap.shared
	@ObservedObject private var learnState = MIDILearnState.shared
	@State private var showVolumeClearAlert = false

	private var borderStyle: StrokeStyle {
		StrokeStyle(
			lineWidth: !isBound ? 1 : 0.5,
			dash: !isBound ? [4, 4] : []
		)
	}

	private var ledState: LED_STATUS_ENUM {
		if (!isBound && isLearnMode && !learnState.pendingVolume) {
			return .empty
		} else if (isBound) {
			return .binded
		} else if (learnState.pendingVolume) {
			return .waiting
		} else {
			return .off
		}
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 8) {
			HStack {
				CText(
					text: "→ Master Volume",
					size: isiPad ? 12 : 11,
					color: AppColors.WHITE
				)

				Spacer()
				
				if isBound {
					Button(action: { showVolumeClearAlert = true }) {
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
					.alert("Clear volume binding?", isPresented: $showVolumeClearAlert) {
						Button("Cancel", role: .cancel) { }
						Button("Clear Volume", role: .destructive) {
							MIDIControlMap.shared.removeVolumeLevelBindings()
						}
					} message: {
						Text("This will remove the MIDI note binding for master volume.")
							.font(.custom("KodeMono-Bold", size: isiPad ? 10 : 9))
							.foregroundColor(AppColors.GRAY_LIGHTER)
					}
				}
			}
			.padding(.bottom, 5)

			// Master Volume
			Button(
				action: {
					guard isLearnMode else {
						return
					};

					learnState.toggleVolumeLearning()
				}
			) {
				HStack(spacing: 6) {
					LedPill(state: ledState)

					if !isBound && isLearnMode && !learnState.pendingVolume {
						CText(
							text: "tap to add",
							size: isiPad ? 10 : 9,
							color: AppColors.WHITE
						)
					} else {
						CText(
							text: learnState.pendingVolume ? "Listening…" : "Vol. Level",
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
					AppColors.GRAY.opacity(learnState.pendingVolume ? 0.35 : 0.25)
				)
				.cornerRadius(6)
				.overlay(
					RoundedRectangle(cornerRadius: 4)
						.stroke(
							AppColors.GRAY.opacity(
								(!isBound && isLearnMode && !learnState.pendingVolume) ? 0.9 : 0.5
							),
							style: borderStyle
						)
				)
			}
			.buttonStyle(.plain)
			// .Master Volume
		}
	}

	private var boundNote: UInt8? {
		MIDIControlMap.shared.bindings.compactMap { binding -> UInt8? in
			if case .cycleVolumeLevel = binding.action { return binding.midiNote }
			return nil
		}.first
	}

	private var isBound: Bool {
		boundNote != nil
	}

}
