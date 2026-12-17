//
//  MidiMapDevices.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/12/26.
//

import SwiftUI
import CoreMIDI
import CoreData

struct MidiMapDevices: View {
	let activeDevice: DeviceModel
	let isiPad: Bool
	let isLearnMode: Bool

	@ObservedObject private var controlMap = MIDIControlMap.shared
	@ObservedObject private var learnState = MIDILearnState.shared

	private let devices: [(label: String, model: DeviceModel)] = [
		("Maker", .maker),
		("Dev_1", .dv14),
		("Dev_2", .dv55),
		("Dev_3", .dv5),
		("Dev_4", .dvj)
	]

	@State private var showDevicesClearAlert = false

	var body: some View {
		VStack(alignment: .leading, spacing: 8) {
			HStack {
				CText(
					text: "MIDI → Maker & Preset Devices",
					size: isiPad ? 12 : 11,
					color: AppColors.WHITE
				)

				Spacer()

				Button(action: { showDevicesClearAlert = true }) {
					HStack(alignment: .center, spacing: 5) {
						Image(systemName: "trash")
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
				.alert("Clear all device bindings?", isPresented: $showDevicesClearAlert) {
					Button("Cancel", role: .cancel) { }
					Button("Clear Devices", role: .destructive) {
						MIDIControlMap.shared.removeDeviceBindings()
					}
				} message: {
					CText(
						text: "This will remove all MIDI note bindings for device switching.",
						size: isiPad ? 10 : 9,
						color: AppColors.GRAY_LIGHTER
					)
				}
			}
			.padding(.bottom, 5)

			HStack(spacing: 8) {
				ForEach(Array(devices.enumerated()), id: \.element.model) { index, device in
					let boundNote = boundNote(for: device.model)

					MidiMapButton(
						text: device.label,
						isBound: boundNote != nil,
						boundNote: boundNote,
						isMapMode: true,
						isLearning: learnState.pendingDevice == device.model && isLearnMode,
						isLearnMode: isLearnMode,
						deviceColor: .blue,
						isiPad: isiPad,
						onTap: {
							guard isLearnMode else { return }
							if learnState.pendingDevice == device.model {
								learnState.pendingDevice = nil
							} else {
								learnState.beginLearningDevice(device.model)
							}
						},
						onDelete: {
							if learnState.pendingDevice == device.model { learnState.pendingDevice = nil }
							MIDIControlMap.shared.removeDeviceBinding(device: device.model)
						}
					)
				}
			}
		}
	}

	private func boundNote(for device: DeviceModel) -> UInt8? {
		MIDIControlMap.shared.bindings
			.compactMap { binding -> (note: UInt8, dev: DeviceModel)? in
				if case .switchDevice(let dev) = binding.action { return (binding.midiNote, dev) }
				return nil
			}
			.first { $0.dev == device }?.note
		}

	}
