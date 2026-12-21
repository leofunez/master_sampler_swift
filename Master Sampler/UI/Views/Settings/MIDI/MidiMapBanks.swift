//
//  MidiMapBanks.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/12/26.
//

import SwiftUI
import CoreMIDI
import CoreData

struct MidiMapBanks: View {

	let activeDevice: DeviceModel
	let isiPad: Bool
	let isLearnMode: Bool

	@ObservedObject private var controlMap = MIDIControlMap.shared
	@ObservedObject private var learnState = MIDILearnState.shared
	@State private var showBanksClearAlert = false

	private var bankLetters: [String] = ["A", "B", "C", "D", "E"]

	var body: some View {
		VStack(alignment: .leading, spacing: 8) {
			HStack {
				CText(
					text: "→ Pad Banks",
					size: isiPad ? 12 : 11,
					color: AppColors.WHITE
				)

				Spacer()

				if hasAnyBankBinding {
					Button(
							action: {
								showBanksClearAlert = true
						}
					) {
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
								size: isiPad ? 11 : 10,
								color: AppColors.WHITE
							)
						}
					}
					.buttonStyle(.plain)
					.alert("Clear all bank bindings?", isPresented: $showBanksClearAlert) {
						Button("Cancel", role: .cancel) { }
						Button("Clear Banks", role: .destructive) {
							MIDIControlMap.shared.removeBankBindings()
						}
					} message: {
						Text("This will remove all MIDI note bindings for bank switching.")
							.font(.custom("KodeMono-Bold", size: isiPad ? 10 : 9))
							.foregroundColor(AppColors.GRAY_LIGHTER)
					}
				}
			}
			.padding(.bottom, 5)

			HStack(spacing: 8) {
				ForEach(Array(bankLetters.enumerated()), id: \.element) { index, bankletter in
					let boundNote = boundNote(for: bankletter)

					MidiMapButton(
						text: bankletter,
						isBound: boundNote != nil,
						boundNote: boundNote,
						isMapMode: true,
						isLearning: learnState.pendingBank == bankletter && isLearnMode,
						isLearnMode: isLearnMode,
						deviceColor: .blue,
						isiPad: isiPad,
						onTap: { guard isLearnMode else { return }; if learnState.pendingBank == bankletter { learnState.pendingBank = nil } else { learnState.beginLearningBank(bankletter) } },
						onDelete: { if learnState.pendingBank == bankletter { learnState.pendingBank = nil }; MIDIControlMap.shared.removeBankBinding(bank: bankletter) }
					)
				}
			}
		}
	}

	/// Whether any bank-switching note is mapped (drives Clear visibility).
	private var hasAnyBankBinding: Bool {
		controlMap.bindings.contains { binding in
			if case .switchBank = binding.action { return true }
			return false
		}
	}

	private func boundNote(for bank: String) -> UInt8? {
		MIDIControlMap.shared.bindings
			.compactMap { binding -> (note: UInt8, bank: String)? in
				if case .switchBank(let b) = binding.action { return (binding.midiNote, b) }
				return nil
			}
			.first { $0.bank == bank }?
			.note
		}
	}
