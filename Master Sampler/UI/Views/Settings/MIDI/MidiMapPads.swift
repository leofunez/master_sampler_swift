//
//  MidiMapPads.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/12/26.
//

import SwiftUI
import CoreMIDI
import CoreData

struct MidiMapPads: View {

	let isConnected: Bool
	let activeDevice: DeviceModel
	let isiPad: Bool
	let isLearnMode: Bool

	@ObservedObject private var controlMap = MIDIControlMap.shared
	@ObservedObject private var learnState = MIDILearnState.shared

	@State private var showPadsClearAlert = false

	@AppStorage("selectedMIDISet") var selectedSet: String = "Set 1"

	private var gridCols: Int { isiPad ? 4 : 3 }
	private var gridRows: Int { isiPad ? 5 : 5 }
	private var gridTotalPads: Int { gridCols * gridRows }
	private var gridSpacing: CGFloat = 8

	private var cellSize: CGFloat { isiPad ? 100 : 90 }

	private var gridWidth: CGFloat {
		if isiPad {
			return 4 * cellSize + 3 * gridSpacing
		} else {
			return 3 * cellSize + 2 * gridSpacing
		}
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 16) {
			HStack(alignment: .center) {
				CText(
					text: "→ Pads",
					size: isiPad ? 12 : 11,
					color: AppColors.WHITE
				)

				Spacer()

				if hasAnyPadBinding {
					Button(action: { showPadsClearAlert = true }) {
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
					.alert("Clear all pad bindings?", isPresented: $showPadsClearAlert) {
						Button("Cancel", role: .cancel) { }
						Button("Clear Pads", role: .destructive) {
							MIDIControlMap.shared.removePadBindings()
						}
					} message: {
						Text("This will remove all MIDI note bindings for pad positions.")
							.font(.custom("KodeMono-Bold", size: isiPad ? 10 : 9))
							.foregroundColor(AppColors.GRAY_LIGHTER)
					}
				}
			}
			.padding(.vertical, 4)

			VStack(alignment: .leading, spacing: 8) {
				LazyVGrid(
					columns: Array(repeating: GridItem(.flexible(), spacing: gridSpacing), count: gridCols),
					spacing: gridSpacing
				) {
					ForEach(1...gridTotalPads, id: \.self) { position in
						let boundNote = midiNoteForPosition(position)

						MidiMapButton(
							text: String(format: "%02d", position),
							isBound: boundNote != nil,
							boundNote: boundNote,
							isMapMode: true,
							isLearning: learnState.pendingPadPosition == position && isLearnMode,
							isLearnMode: isLearnMode,
							deviceColor: isLearnMode ? AppColors.GREEN : AppColors.GRAY,
							isiPad: isiPad,
							onTap: {
								guard isLearnMode else {
									return
								}

								if learnState.pendingPadPosition == position {
									learnState.pendingPadPosition = nil
								} else {
									learnState.beginLearningPad(position: position)
								}
							},
							onDelete: {
								if learnState.pendingPadPosition == position {
									learnState.pendingPadPosition = nil
								}

								MIDIControlMap.shared.removePadBinding(position: position)
							}
						)
					}
				}
				.frame(width: gridWidth)
			}
			.padding(.vertical, 4)
		}
	}

	/// Whether any pad note is mapped (drives Clear visibility).
	private var hasAnyPadBinding: Bool {
		controlMap.bindings.contains { binding in
			if case .playPad = binding.action { return true }
			return false
		}
	}

	private func midiNoteForPosition(_ position: Int) -> UInt8? {
		MIDIControlMap.shared.bindings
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
