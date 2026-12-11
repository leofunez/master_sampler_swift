//
//  SettingsMIDIView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 7/12/26.
//

import SwiftUI
import CoreMIDI

/// MIDI controller settings: connection status.
///
/// Devices are detected automatically via CoreMIDI notifications — no manual
/// connect step is required. When a known controller (AKAI MPD218, M-VAVE
/// SMC-PAD, JAMJUM JP-1, Casio, etc.) connects via USB-C or Bluetooth, the
/// app auto-binds its pads to grid positions automatically.
///
/// The connection card below shows the connected device brand/name, or a
/// "no device" message with instructions when nothing is plugged in.
struct SettingsMIDIView: View {
	@State private var isConnected = false
	@State private var connectedDeviceName = ""
	@State private var isRescanning = false

	@ObservedObject private var controlMap = MIDIControlMap.shared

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
							size: isiPad ? 13 : 12,
							color: AppColors.WHITE
						)

						Spacer()

						// Rescan button — re-enumerate MIDI sources
						Button(action: {
							isRescanning = true
							MIDIManager.shared.start()
							MIDIManager.shared.refreshSources()
							updateConnectionStatus()
							// Briefly show the rescanning state so the user gets feedback.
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
					}

					Divider(height: 1, paddingTop: 5, paddingBottom: 5)

					// MARK: - Connection Status Card
					VStack(alignment: .leading, spacing: 8) {
						HStack(spacing: 8) {
							Circle()
								.fill(isConnected ? AppColors.MINI_GREEN_ON : AppColors.MINI_TEXT_OFF)
								.frame(width: 10, height: 10)
							CText(
								text: isConnected ? "Connected" : "Not Connected",
								size: isiPad ? 14 : 13,
								color: isConnected ? AppColors.WHITE : AppColors.GRAY_LIGHTER
							)
							Spacer()
						}

						if isConnected {
							CText(
								text: connectedDeviceName,
								size: isiPad ? 13 : 12,
								color: AppColors.GRAY_LIGHTER
							)
						} else {
							CText(
								text: "There is no MIDI device connected to this app.",
								size: isiPad ? 11 : 10,
								color: AppColors.GRAY_LIGHTER,
								lineLimit: nil
							)
							CText(
								text: "Connect a USB-C MIDI device (keyboard, pad controller, etc.) and it will be detected automatically.",
								size: isiPad ? 11 : 10,
								color: AppColors.GRAY_LIGHTER,
								lineLimit: nil
							)
						}
					}
					.padding(16)
					.background(AppColors.DARKER)
					.cornerRadius(12)
				}
				.frame(maxWidth: .infinity)
			}
			.onAppear {
				// Auto-connect: enumerate and open MIDI sources when this view appears.
				MIDIManager.shared.start()
				MIDIManager.shared.refreshSources()
				updateConnectionStatus()

				MIDIManager.shared.onMIDIMessage = { status, note, velocity in
					MIDIMapper.shared.handle(status: status, note: note, velocity: velocity)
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

	// MARK: - Helpers

	private func updateConnectionStatus() {
		isConnected = !MIDIManager.shared.sources.isEmpty
		if let first = MIDIManager.shared.sources.first {
			connectedDeviceName = MIDIManager.shared.endpointName(first)
		} else {
			connectedDeviceName = "Disconnected"
		}
	}
}
