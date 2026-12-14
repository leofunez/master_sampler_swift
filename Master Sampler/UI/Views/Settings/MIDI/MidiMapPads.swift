//
//  MidiMapNotesView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/12/26.
//

import SwiftUI
import CoreMIDI
import CoreData

/// Map Notes toggle + flat mini pads grid + Clear All button.
/// Only shown when a MIDI device is connected.
struct MidiMapPadsView: View {

	let isConnected: Bool
	let activeDevice: DeviceModel
	let isiPad: Bool

	@ObservedObject private var controlMap = MIDIControlMap.shared

	/// When Map Notes is ON, tapping a pad sets this to that position,
	/// then the next MIDI Note On binds that note to .playPad(position:).
	@State private var mapNotesEnabled = false
	@State private var learnPendingPosition: Int? = nil

	/// Whether the Clear All confirmation alert is showing.
	@State private var showResetAlert = false

	/// Shared bank state with PadsView so the grid shows the selected bank.
	@AppStorage("selectedMIDISet") var selectedSet: String = "Set 1"

	// MARK: - Grid Layout

	private var gridCols: Int { isiPad ? 4 : 3 }
	private var gridRows: Int { isiPad ? 5 : 5 }
	private var gridTotalPads: Int { gridCols * gridRows }
	private var gridSpacing: CGFloat = 8

	/// Cell size — larger to make pads easier to tap.
	private var cellSize: CGFloat { isiPad ? 80 : 66 }

	private var gridWidth: CGFloat {
		if isiPad {
			return 4 * cellSize + 3 * gridSpacing
		} else {
			return 3 * cellSize + 2 * gridSpacing
		}
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 16) {
			// MARK: - Map Notes toggle
			HStack(alignment: .center, spacing: 12) {
				CText(
					text: "MIDI → Pads",
					size: isiPad ? 12 : 11,
					color: AppColors.WHITE
				)

				Spacer()
				
				// Clean pads mapping button here
				
				/*
				Toggle("", isOn: $mapNotesEnabled)
				.tint(AppColors.GRAY_LIGHTER)
				.labelsHidden()
				 */
			}
			.padding(.vertical, 4)

			Divider(height: 1, paddingTop: 5, paddingBottom: 5)

			// MARK: - Flat Mini Pads Grid
			VStack(alignment: .leading, spacing: 8) {
				CText(
					text: mapNotesEnabled ? "MAP NOTES" : "PAD GRID",
					size: isiPad ? 12 : 11,
					color: AppColors.GRAY_LIGHTER
				)

				LazyVGrid(
					columns: Array(
						repeating: GridItem(.flexible(), spacing: gridSpacing),
						count: gridCols
					),
					spacing: gridSpacing
				) {
					ForEach(1...gridTotalPads, id: \.self) { position in
						let boundNote = midiNoteForPosition(position)

						MidiMapButton(
							text: String(format: "%02d", position),
							isBound: boundNote != nil,
							boundNote: boundNote,
							isLearning: learnPendingPosition == position,
							onTap: {
								guard mapNotesEnabled else { return }

								if learnPendingPosition == position {
									learnPendingPosition = nil // cancel learn
								} else {
									learnPendingPosition = position // start learn
								}
							}
						)
					}
				}
				.frame(width: gridWidth)
			}
			.padding(.vertical, 4)

			// MARK: - Clear All button (outside the grid)
			HStack(alignment: .center) {
				Spacer()
				Button(action: { showResetAlert = true }) {
					CText(
						text: "CLEAR ALL",
						size: isiPad ? 11 : 10,
						color: AppColors.RED
					)
				}
				.buttonStyle(.plain)
				.alert("Clear all MIDI bindings?", isPresented: $showResetAlert) {
					Button("Cancel", role: .cancel) { }
					Button("Clear All", role: .destructive) {
						MIDIControlMap.shared.clearAll()
					}
				} message: {
					CText(
						text: "This will remove all MIDI note bindings for pads and device/bank switching.",
						size: isiPad ? 10 : 9,
						color: AppColors.GRAY_LIGHTER
					)
				}
				Spacer()
			}
			.padding(.vertical, 8)
			.onAppear {
				// Route incoming MIDI notes for learn mode binding.
				MIDIManager.shared.onMIDIMessage = { status, note, velocity in
					// If in learn mode, capture the note for binding instead of routing to MIDIMapper.
					if let pendingPosition = learnPendingPosition {
						let command = status & 0xF0
						if command == 0x90, velocity > 0 { // Note On
							let binding = MIDIBinding(
								midiNote: note,
								action: .playPad(position: pendingPosition)
							)
							MIDIControlMap.shared.set(binding)
							print("🎹 MIDI Learn: note \(note) → Position \(pendingPosition)")
							learnPendingPosition = nil
						} else {
							MIDIMapper.shared.handle(status: status, note: note, velocity: velocity)
						}
					} else {
						MIDIMapper.shared.handle(status: status, note: note, velocity: velocity)
					}
				}
			}
		}
	}

	/// Formats a set name (e.g. "Set 1" → "set_1") for dictionary lookup.
	private func formatSet(setName: String) -> String {
		let lowercased = setName.lowercased()
		return lowercased.replacingOccurrences(of: " ", with: "_")
	}

	/// Returns the bound MIDI note number for a grid position, or nil if none.
	private func midiNoteForPosition(_ position: Int) -> UInt8? {
		return MIDIControlMap.shared.bindings
			.compactMap { binding -> (note: UInt8, pos: Int)? in
				if case .playPad(let pos) = binding.action {
					return (binding.midiNote, pos)
				}
				return nil
			}
			.first { $0.pos == position }?
			.note
	}

}


