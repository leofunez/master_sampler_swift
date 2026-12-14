//
//  MidiMapBanks.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/12/26.
//

import SwiftUI
import CoreMIDI
import CoreData

/// Maps MIDI notes to bank/set switching.
/// For Maker: 8 banks A, E, B, F, C, G, D, H.
/// For other devices: 5 banks A, B, C, D, E.
struct MidiMapBanks: View {

	let activeDevice: DeviceModel
	let isiPad: Bool

	@ObservedObject private var controlMap = MIDIControlMap.shared

	/// Which position is currently learning a MIDI note (nil = none).
	@State private var learnPendingPosition: Int? = nil

	/// Whether the Clear Banks confirmation alert is showing.
	@State private var showBanksClearAlert = false

	/// Bank letters available for the current device.
	private var bankLetters: [String] {
		if activeDevice == .maker {
			return ["A", "E", "B", "F", "C", "G", "D", "H"]
		} else {
			return ["A", "B", "C", "D", "E"]
		}
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 8) {
			HStack {
				CText(
					text: "MIDI → Bank",
					size: isiPad ? 12 : 11,
					color: AppColors.WHITE
				)
				
				Spacer()
				
				Button(action: { showBanksClearAlert = true }) {
					HStack(alignment: .center, spacing: 5) {
						Image(systemName: "trash")
							.font(.system(size: isiPad ? 11 : 10, weight: .bold))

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
					CText(
						text: "This will remove all MIDI note bindings for bank switching.",
						size: isiPad ? 10 : 9,
						color: AppColors.GRAY_LIGHTER
					)
				}
			}
			.padding(.bottom, 5)

			HStack(spacing: 6) {
				ForEach(Array(bankLetters.enumerated()), id: \.element) { index, bankletter in
					MidiMapButton(
						text: bankletter,
						isBound: boundNote(for: bankletter) != nil,
						boundNote: boundNote(for: bankletter),
						isLearning: learnPendingPosition == index,
						onTap: {
							guard learnPendingPosition == nil else { return }
							learnPendingPosition = index
						}
					)
				}
			}
		}
		.onAppear {
			let previousHandler = MIDIManager.shared.onMIDIMessage
			MIDIManager.shared.onMIDIMessage = { status, note, velocity in
				if let pendingPosition = learnPendingPosition {
					let command = status & 0xF0
					if command == 0x90, velocity > 0 { // Note On
						let bankLetter = bankLetters[pendingPosition]
						let binding = MIDIBinding(
							midiNote: note,
							action: .switchBank(bank: bankLetter)
						)
						MIDIControlMap.shared.set(binding)
						print("🎹 MIDI Learn: note \(note) → Bank \(bankLetter)")
						learnPendingPosition = nil
					} else {
						previousHandler?(status, note, velocity)
					}
				} else {
					previousHandler?(status, note, velocity)
				}
			}
		}
	}

	/// Returns the bound MIDI note for a bank letter, or nil if none.
	private func boundNote(for bank: String) -> UInt8? {
		return MIDIControlMap.shared.bindings
			.compactMap { binding -> (note: UInt8, bank: String)? in
				if case .switchBank(let b) = binding.action {
					return (binding.midiNote, b)
				}
				return nil
			}
			.first { $0.bank == bank }?
			.note
	}
}
