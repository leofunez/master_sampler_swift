//
//  MidiMapDevices.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/12/26.
//

import SwiftUI
import CoreMIDI
import CoreData

/// Maps MIDI notes to device switching.
/// Each button, when tapped in learn mode, waits for a MIDI note to bind
/// that note to switch to the corresponding device.
struct MidiMapDevices: View {
	let activeDevice: DeviceModel
	let isiPad: Bool

	@ObservedObject private var controlMap = MIDIControlMap.shared

	/// Which position is currently learning a MIDI note (nil = none).
	@State private var learnPendingPosition: Int? = nil

	/// Device options available for mapping.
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
							.font(.system(size: isiPad ? 11 : 10, weight: .bold))
						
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
					MidiMapButton(
						text: device.label,
						isBound: boundNote(for: device.model) != nil,
						boundNote: boundNote(for: device.model),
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
						let deviceModel = devices[pendingPosition].model
						let binding = MIDIBinding(
							midiNote: note,
							action: .switchDevice(device: deviceModel)
						)
						MIDIControlMap.shared.set(binding)
						print("🎹 MIDI Learn: note \(note) → Device \(deviceModel.rawValue)")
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

	/// Returns the bound MIDI note for a device, or nil if none.
	private func boundNote(for device: DeviceModel) -> UInt8? {
		return MIDIControlMap.shared.bindings
			.compactMap { binding -> (note: UInt8, dev: DeviceModel)? in
				if case .switchDevice(let dev) = binding.action {
					return (binding.midiNote, dev)
				}
				return nil
			}
			.first { $0.dev == device }?
			.note
	}
}
