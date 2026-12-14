//
//  SettingsMIDIView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 7/12/26.
//

import SwiftUI
import CoreMIDI
import CoreData

/// MIDI controller settings: connection status.
///
/// Devices are detected automatically via CoreMIDI notifications — no manual
/// connect step is required. When a known controller (AKAI MPD218, M-VAVE
/// SMC-PAD, JAMJUM JP-1, Casio, etc.) connects via USB-C or Bluetooth, the
/// app auto-binds its pads to grid positions automatically.
///
/// The connection card below shows the connected device brand/name, or a
/// "no device" message with instructions when nothing is plugged in.
///
/// A flat mini pads grid (MidiMapNotesView) shows each grid position with its
/// index, bound MIDI note number, and mapped sound name. When "Map Notes" is
/// ON, tapping a pad puts it in learn mode — press a key on your MIDI device
/// to bind it. Bound pads show a small remove (x) button to clear the mapping.
struct SettingsMIDIView: View {

	@Environment(\.managedObjectContext) private var viewContext

	@FetchRequest(
		entity: DeviceEnt.entity(),
		sortDescriptors: []
	) private var currentDeviceDB: FetchedResults<DeviceEnt>

	/// The active device, read from Core Data (the same source DevicesButtons
	/// persists to). Falls back to .dv14 if no device is stored yet.
	private var activeDevice: DeviceModel {
		if let name = currentDeviceDB.first?.name,
		   let device = DeviceModel(rawValue: name) {
			return device
		}
		return .dv14
	}

	@State private var isConnected = false
	@State private var connectedDeviceName = ""
	@State private var isRescanning = false

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	var body: some View {
		NavigationStack {
			ScrollView {
				VStack(alignment: .leading, spacing: 16) {
					// MARK: - Header Row: MIDI Controller label + Rescan
					HStack {
						Image(systemName: "pianokeys")
							.foregroundColor(.white)
							.font(
								.system(
									size: isiPad ? 16 : 15,
									weight: .medium
								)
							)

						CText(
							text: "MIDI Controller",
							size: isiPad ? 12 : 11,
							color: AppColors.WHITE
						)

						Spacer()

						// Rescan button — re-enumerate MIDI sources
						/*
						Button(action: {
							isRescanning = true
							MIDIManager.shared.start()
							MIDIManager.shared.refreshSources()
							updateConnectionStatus()
							DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
								isRescanning = false
							}
						}) {
							CText(
								text: isRescanning ? "RESCANNING…" : "RESCAN",
								size: isiPad ? 11 : 10,
								color: isRescanning ? AppColors.MINI_GREEN_ON : AppColors.WHITE
							)
						}
						.padding(.horizontal, 8)
						.padding(.vertical, 4)
						.background(Capsule().stroke(AppColors.MINI_TEXT_OFF, lineWidth: 1))
						.buttonStyle(.plain)
						.disabled(isRescanning)
						 */
					}

					Divider(height: 1, paddingTop: 5, paddingBottom: 5)

					// MARK: - MIDI Mapping Views (only when device is connected)
					if isConnected {
						MidiMapDevices(
							activeDevice: activeDevice,
							isiPad: isiPad
						)

						Divider(height: 1, paddingTop: 5, paddingBottom: 5)

						MidiMapBanks(
							activeDevice: activeDevice,
							isiPad: isiPad
						)

						Divider(height: 1, paddingTop: 5, paddingBottom: 5)

						MidiMapRepeat(
							isiPad: isiPad
						)

						Divider(height: 1, paddingTop: 5, paddingBottom: 5)

						MidiMapPads(
							isConnected: isConnected,
							activeDevice: activeDevice,
							isiPad: isiPad
						)
					}

					MidiConnectionStatusCard(
						isConnected: isConnected,
						isiPad: isiPad,
						deviceName: connectedDeviceName
					)
				}
				.frame(maxWidth: .infinity)
			}
			.onAppear {
				// Auto-connect: enumerate and open MIDI sources when this view appears.
				MIDIManager.shared.start()
				MIDIManager.shared.refreshSources()
				updateConnectionStatus()

				// Set up MIDI device switching closures
				MIDIMapper.shared.onSwitchDevice = { device in
					let context = viewContext
					let deviceEnt: DeviceEnt
					if let existing = currentDeviceDB.first {
						deviceEnt = existing
					} else {
						deviceEnt = DeviceEnt(context: context)
					}
					deviceEnt.name = device.rawValue
					try? context.save()
					print("🎹 MIDI: Switched device to \(device.rawValue)")
				}

				// Set up MIDI bank switching closures
				MIDIMapper.shared.onSwitchBank = { bank in
					print("🎹 MIDI: Switched bank to \(bank)")
					// Bank switching is handled by the active view (PadsView/MakerView)
					// which observes its own state. The binding is saved for reference.
				}
			}
			.onDisappear {
			}
			// React to MIDI device connect/disconnect so the connection
			// status (green/gray dot) stays accurate even when the user
			// plugs/unplugs a device without revisiting this view.
			.onReceive(MIDIManager.shared.$sources) { _ in
				updateConnectionStatus()
			}
		}
	}

	private func updateConnectionStatus() {
		isConnected = !MIDIManager.shared.sources.isEmpty
		if let first = MIDIManager.shared.sources.first {
			connectedDeviceName = MIDIManager.shared.endpointName(first)
		} else {
			connectedDeviceName = "Disconnected"
		}
	}
}
