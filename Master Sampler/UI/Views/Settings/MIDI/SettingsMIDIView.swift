//
//  SettingsMIDIView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 7/12/26.
//

import SwiftUI
import CoreMIDI
import CoreData

struct SettingsMIDIView: View {
	@FetchRequest(entity: DeviceEnt.entity(), sortDescriptors: []) private var currentDeviceDB: FetchedResults<DeviceEnt>

	private var activeDevice: DeviceModel {
		if let name = currentDeviceDB.first?.name, let device = DeviceModel(rawValue: name) { return device }
		return .dv14
	}

	@State private var isConnected = false
	@State private var connectedDeviceName = ""
	@State private var isRescanning = false
	@State private var showClearAllAlert = false
	@State private var isLearnMode = false

	@ObservedObject private var bluetooth = MIDIBluetoothConnector.shared

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}
	
	// Takes the sources array explicitly: @Published emits in willSet, so
	// re-reading MIDIManager.shared.sources inside onReceive would return
	// the stale (pre-assignment) list and the card would never update live.
	private func updateConnectionStatus(sources: [MIDIEndpointRef]) {
		isConnected = !sources.isEmpty
		if let first = sources.first {
			connectedDeviceName = MIDIManager.shared.endpointName(first)
		} else {
			connectedDeviceName = "Disconnected"
			// No controller to capture notes from — cancel any pending learn.
			MIDILearnState.shared.clearAllPending()
		}
	}
	
	// Whether any MIDI binding (device, bank, pad, or repeat) currently exists.
	private var hasAnyBoundMidiNote: Bool {
		return !MIDIControlMap.shared.bindings.isEmpty
	}
	
	private var clearAll: some View {
		HStack(spacing: 6) {
			Image(systemName: "trash")
				.font(
					.system(
						size: isiPad ? 11 : 10,
						weight: .bold
					)
				)

			CText(
				text: "CLEAR ALL",
				size: isiPad ? 11 : 10,
				color: AppColors.WHITE
			)
		}
		.frame(maxWidth: .infinity)
		.padding(.vertical, 14)
		.background(AppColors.RED_DARK)
		.cornerRadius(6)
		.overlay(RoundedRectangle(cornerRadius: 4).stroke(AppColors.RED, lineWidth: 1))
		.buttonStyle(.plain)
		.onTapGesture { showClearAllAlert = true }
		.alert("Clear all MIDI bindings?", isPresented: $showClearAllAlert) {
			Button("Cancel", role: .cancel) { }
			Button("Clear All", role: .destructive) {
				MIDIControlMap.shared.clearAll()
			}
		} message: {
			CText(
				text: "This will remove all MIDI note bindings for devices, banks, pads, and repeat toggle.",
				size: isiPad ? 10 : 9,
				color: AppColors.GRAY_LIGHTER
			)

			CText(
				text: "This will remove all MIDI note bindings for devices, banks, pads, and repeat toggle.",
				size: isiPad ? 11 : 10,
				color: AppColors.GRAY_LIGHTER, lineLimit: nil
			)
		}
	}

	// Bluetooth MIDI: scan/connect devices on demand. After activation
	// CoreMIDI owns the link, so the connection card above reflects BLE
	// devices exactly like USB ones.
	private var bluetoothSection: some View {
		VStack(alignment: .leading, spacing: 10) {
			HStack(spacing: 10) {
				CText(
					text: "Bluetooth MIDI",
					size: isiPad ? 12 : 11,
					color: AppColors.WHITE,
					weight: .bold
				)

				Spacer()

				Button(action: {
					if bluetooth.isScanning {
						bluetooth.stopScanning()
					} else {
						bluetooth.startScanning()
					}
				}) {
					CText(
						text: bluetooth.isScanning ? "STOP" : "SCAN",
						size: isiPad ? 11 : 10,
						color: AppColors.DARKEST
					)
					.padding(.horizontal, 12)
					.padding(.vertical, 8)
					.background(AppColors.WHITE)
					.cornerRadius(6)
				}
				.buttonStyle(.plain)
			}

			if bluetooth.managerState == .unauthorized {
				CText(
					text: "Bluetooth permission denied. Enable Master Sampler in Settings → Privacy & Security → Bluetooth.",
					size: isiPad ? 10 : 9,
					color: AppColors.GRAY_LIGHTER,
					lineLimit: nil
				)
			} else if bluetooth.managerState == .poweredOff {
				CText(
					text: "Bluetooth is off. Turn it on in Settings → Bluetooth, then tap SCAN.",
					size: isiPad ? 10 : 9,
					color: AppColors.GRAY_LIGHTER,
					lineLimit: nil
				)
			} else if bluetooth.isScanning && bluetooth.discovered.isEmpty {
				CText(
					text: "Scanning… put your Bluetooth MIDI device in pairing mode.",
					size: isiPad ? 10 : 9,
					color: AppColors.GRAY_LIGHTER,
					lineLimit: nil
				)
			} else if !bluetooth.isScanning && bluetooth.discovered.isEmpty && bluetooth.activatedUUIDs.isEmpty {
				CText(
					text: "Tap SCAN, then connect your Bluetooth MIDI device.",
					size: isiPad ? 10 : 9,
					color: AppColors.GRAY_LIGHTER,
					lineLimit: nil
				)
			}

			ForEach(bluetooth.discovered) { device in
				let isActive = bluetooth.activatedUUIDs.contains(device.id)

				HStack(spacing: 10) {
					CText(
						text: device.name,
						size: isiPad ? 11 : 10,
						color: AppColors.WHITE
					)

					Spacer()

					Button(action: {
						if isActive {
							bluetooth.disconnect(uuid: device.id)
						} else {
							bluetooth.connect(device.peripheral)
						}
					}) {
						CText(
							text: isActive ? "Disconnect" : "Connect",
							size: isiPad ? 11 : 10,
							color: isActive ? AppColors.WHITE : AppColors.DARKEST
						)
						.padding(.horizontal, 12)
						.padding(.vertical, 8)
						.background(isActive ? AppColors.RED_DARK : AppColors.WHITE)
						.cornerRadius(6)
					}
					.buttonStyle(.plain)
				}
			}
		}
		.padding(16)
		.background(AppColors.DARKER)
		.cornerRadius(8)
	}

	// Beta notice shown at the top of the MIDI tab while the feature matures.
	// Delete this property and its insertion in body when MIDI leaves beta.
	private var betaBanner: some View {
		HStack(alignment: .top, spacing: 10) {
			Image(systemName: "flask.fill")
				.foregroundColor(AppColors.YELLOW)
				.font(.system(size: isiPad ? 14 : 12))

			VStack(alignment: .leading, spacing: 4) {
				CText(
					text: "Beta version",
					size: isiPad ? 12 : 11,
					color: AppColors.WHITE,
					weight: .bold
				)

				CText(
					text: "Esta función es nueva y está en pruebas: puede fallar con algunos dispositivos o cambiar sin previo aviso. Si algo no funciona, reconecta el dispositivo e inténtalo de nuevo. ¡Gracias por probarla!",
					size: isiPad ? 10 : 9,
					color: AppColors.GRAY_LIGHTER,
					lineLimit: nil
				)
			}
		}
		.padding(16)
		.frame(maxWidth: .infinity, alignment: .leading)
		.background(AppColors.DARKER)
		.cornerRadius(8)
		.overlay(RoundedRectangle(cornerRadius: 8).stroke(AppColors.YELLOW, lineWidth: 1))
	}

	var body: some View {
		NavigationStack {
			ScrollView {
				VStack(alignment: .leading, spacing: 16) {
					betaBanner

					MidiConnectionStatusCard(
						isConnected: isConnected,
						isiPad: isiPad,
						deviceName: connectedDeviceName
					)

					bluetoothSection

					// Mapping Sections (only when device is connected)
					if isConnected {
						Divider(height: 1, paddingTop: 5, paddingBottom: 5)

						HStack(spacing: 10) {
							// Learn button
							Button(action: {
								isLearnMode.toggle()
								
								if !isLearnMode {
									MIDILearnState.shared.clearAllPending()
								}
							}) {
								HStack(spacing: 6) {
									Image(
										systemName: isLearnMode ? "checkmark" : "pencil.line"
									)
									.foregroundColor(AppColors.DARKEST)
									.font(
										.system(
											size: isiPad ? 13 : 12, weight: .medium
										)
									)
									
									CText(
										text: isLearnMode ? "SAVE" : "LEARN",
										size: isiPad ? 11 : 10,
										color: isLearnMode ? AppColors.DARKEST : AppColors.DARKEST
									)
									
									/*
									 if hasAnyBoundMidiNote {
									 CText(
									 text: "[active]",
									 size: isiPad ? 8 : 7,
									 color: AppColors.GRAY_LIGHTER
									 )
									 } else if !isLearnMode {
									 CText(
									 text: "tap to add",
									 size: 7,
									 color: AppColors.GRAY_LIGHTER.opacity(0.6)
									 )
									 }
									 */
								}
							}
							.frame(maxWidth: .infinity)
							.padding(.vertical, 14)
							.background(
								isLearnMode ? Color.green : AppColors.WHITE
							)
							.cornerRadius(6)
							.overlay(
								RoundedRectangle(cornerRadius: 6)
									.stroke(
										isLearnMode ? Color.green : AppColors.WHITE_LIGHT,
										lineWidth: 1
									)
							)
							.buttonStyle(.plain)
							// .Learn button
							
							// Clear All
							clearAll
							// .Clear All
						}

						Divider(height: 1, paddingTop: 5, paddingBottom: 5)

						Grid(horizontalSpacing: 12) {
							GridRow {
								MidiMapVolume(
									isiPad: isiPad,
									isLearnMode: isLearnMode
								)
								.frame(maxWidth: .infinity)
								
								MidiMapRepeat(
									isiPad: isiPad,
									isLearnMode: isLearnMode
								)
								.frame(maxWidth: .infinity)
								.gridCellColumns(2)
							}
						}
						
						Divider(height: 1, paddingTop: 5, paddingBottom: 5)

						MidiMapDevices(
							activeDevice: activeDevice,
							isiPad: isiPad,
							isLearnMode: isLearnMode
						)

						Divider(height: 1, paddingTop: 5, paddingBottom: 5)

						MidiMapBanks(
							activeDevice: activeDevice,
							isiPad: isiPad,
							isLearnMode: isLearnMode
						)

						Divider(height: 1, paddingTop: 5, paddingBottom: 5)

						MidiMapPads(
							isConnected: isConnected,
							activeDevice: activeDevice,
							isiPad: isiPad,
							isLearnMode: isLearnMode
						)

						Divider(height: 1, paddingTop: 5, paddingBottom: 5)
						
						//clearAll
					}
					// .Mapping Sections
				}
				.frame(maxWidth: .infinity)
			}
			.onAppear {
				// Auto-connect: enumerate and open MIDI sources when this view appears.
				MIDIManager.shared.start()
				MIDIManager.shared.refreshSources()
				updateConnectionStatus(sources: MIDIManager.shared.sources)

				// Device/bank switching closures (onSwitchDevice/onSwitchBank)
				// are installed once by PadsView.setupMIDIDeviceSwitching(),
				// which is always in the hierarchy — they must work whether
				// or not this modal is open.

				// Set up the MIDI message handler — captures the next Note On
				// for whichever control MIDILearnState marks as learning.
				// The views store the target itself (device / bank / position),
				// so no view-local index lookup is needed here.
				MIDIManager.shared.onMIDIMessage = { status, note, velocity in
					let command = status & 0xF0
					let learnState = MIDILearnState.shared

					// Capture only a Note On while a learn target is pending.
					// Everything else — including Note Offs when no target is
					// pending — falls through to normal pad routing, so the
					// controller keeps sounding while this screen is open.
					if command == 0x90, velocity > 0, learnState.hasPendingTarget { // Note On
						if let deviceModel = learnState.pendingDevice {
							let binding = MIDIBinding(midiNote: note, action: .switchDevice(device: deviceModel))

							MIDIControlMap.shared.set(binding)
							print("🎹 MIDI Learn: note \(note) → Device \(deviceModel.rawValue)")

							learnState.pendingDevice = nil
						} else if let bankLetter = learnState.pendingBank {
							let binding = MIDIBinding(midiNote: note, action: .switchBank(bank: bankLetter))

							MIDIControlMap.shared.set(binding)

							print("🎹 MIDI Learn: note \(note) → Bank \(bankLetter)")
							learnState.pendingBank = nil
						} else if learnState.isLearningRepeat {
							let binding = MIDIBinding(midiNote: note, action: .toggleRepeat)

							MIDIControlMap.shared.set(binding)
							print("🎹 MIDI Learn: note \(note) → Repeat")

							learnState.isLearningRepeat = false
						} else if learnState.pendingLevel {
							let binding = MIDIBinding(midiNote: note, action: .cycleRepeatLevel)

							MIDIControlMap.shared.set(binding)
							print("🎹 MIDI Learn: note \(note) → Repeat Level")

							learnState.pendingLevel = false
						} else if learnState.pendingVolume {
							let binding = MIDIBinding(midiNote: note, action: .cycleVolumeLevel)

							MIDIControlMap.shared.set(binding)
							print("🎹 MIDI Learn: note \(note) → Master Volume")

							learnState.pendingVolume = false
						} else if let pendingPosition = learnState.pendingPadPosition {
							let binding = MIDIBinding(midiNote: note, action: .playPad(position: pendingPosition))

							MIDIControlMap.shared.set(binding)
							print("🎹 MIDI Learn: note \(note) → Position \(pendingPosition)")

							learnState.pendingPadPosition = nil
						}
					} else {
						MIDIMapper.shared.handle(status: status, note: note, velocity: velocity)
					}
				}
			}
			.onDisappear {
				bluetooth.stopScanning()

				// Cancel any in-flight learn and restore normal pad routing
				// (the handler installed above would otherwise swallow notes).
				MIDILearnState.shared.clearAllPending()
				MIDIManager.shared.onMIDIMessage = { status, note, velocity in
					MIDIMapper.shared.handle(status: status, note: note, velocity: velocity)
				}
			}
			// React to MIDI device connect/disconnect so the connection status stays accurate even when the user plugs/unplugs a device without revisiting this view.
			.onReceive(MIDIManager.shared.$sources) { sources in updateConnectionStatus(sources: sources) }
		}
	}
}
