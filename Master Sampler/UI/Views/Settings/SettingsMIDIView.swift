//
//  SettingsMIDIView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 7/12/26.
//

import SwiftUI
import CoreMIDI

/// MIDI controller settings: connection status, learn mode, and pad-to-position
/// mapping. Mirrors the M-VAVE pad layout (16 pads, 4x4 grid on both iPad
/// and iPhone).
///
/// Bindings are position-based: MIDI note N → app grid position P. When the
/// user changes banks (or devices), the same physical controller pad
/// automatically plays whatever sound is now at that position — no re-setup
/// needed.
///
/// When a known controller (AKAI MPD218, M-VAVE SMC-PAD, JAMJUM JP-1)
/// connects, the app auto-binds all 16 pads to positions 1–16 using the
/// default note map from the reference images. Learn mode can override
/// individual bindings.
///
/// No "search & connect" button is needed: CoreMIDI enumerates USB-C /
/// Lightning and Bluetooth MIDI devices automatically once paired in iOS
/// Settings. This view shows what iOS sees and lets the user bind controller
/// pads to grid positions.
struct SettingsMIDIView: View {
	@State private var isConnected = false
	@State private var connectedDeviceName = ""
	@State private var isLearnMode = false

	@ObservedObject private var controlMap = MIDIControlMap.shared

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	var body: some View {
		NavigationStack {
			ScrollView {
				VStack(alignment: .leading, spacing: 16) {
					// MARK: - Header Row 1: MIDI Controller label
					HStack {
						Image(systemName: "midi")
							.foregroundColor(.white)
							.font(.system(size: isiPad ? 18 : 16, weight: .medium))

						CText(text: "MIDI Controller", size: isiPad ? 16 : 14, color: AppColors.WHITE)
					}
					.padding(.top, 20)

					// MARK: - Header Row 2: Session + Learn
					HStack {
						// Connection status / Session
						HStack(spacing: 6) {
							Circle()
								.fill(isConnected ? AppColors.MINI_GREEN_ON : AppColors.MINI_TEXT_OFF)
								.frame(width: 8, height: 8)
							CText(
								text: "SESSION 1",
								size: isiPad ? 11 : 10,
								color: isConnected ? AppColors.WHITE : AppColors.MINI_TEXT_OFF
							)
						}
						.padding(.horizontal, 8)
						.padding(.vertical, 4)
						.background(Capsule().fill(AppColors.DARKER))

						Spacer()

						// Learn mode toggle
						Button(action: {
							isLearnMode.toggle()
							if !isLearnMode {
								controlMap.learnPendingNote = nil
							}
						}) {
							CText(
								text: isLearnMode ? "LEARN: ON" : "LEARN",
								size: isiPad ? 11 : 10,
								color: isLearnMode ? AppColors.MINI_GREEN_ON : AppColors.WHITE
							)
						}
						.padding(.horizontal, 8)
						.padding(.vertical, 4)
						.background(
							Capsule()
								.stroke(isLearnMode ? AppColors.MINI_GREEN_ON : AppColors.MINI_TEXT_OFF, lineWidth: 1)
						)
					}

					Divider(height: 1, paddingTop: 5, paddingBottom: 5)

					// MARK: - Learn Mode Instructions
					if isLearnMode {
						VStack(alignment: .leading, spacing: 8) {
							CText(
								text: controlMap.learnPendingNote != nil
									? "Tap an app pad to bind MIDI note \(controlMap.learnPendingNote!)"
									: "Press a pad on your controller, then tap an app pad below.",
								size: isiPad ? 12 : 11,
								color: AppColors.GRAY_LIGHTER,
								lineLimit: nil
							)
						}
						.padding(.horizontal, 4)

						Divider(height: 1, paddingTop: 5, paddingBottom: 5)
					}

					// MARK: - Connect MIDI Button
					Button(action: {
						MIDIManager.shared.start()
						MIDIManager.shared.refreshSources()
						updateConnectionStatus()
					}) {
						HStack {
							Image(systemName: isConnected ? "link.circle.fill" : "link.circle")
								.foregroundColor(isConnected ? AppColors.MINI_GREEN_ON : AppColors.WHITE)
							CText(
								text: isConnected ? "MIDI Connected: \(connectedDeviceName)" : "Connect MIDI",
								size: isiPad ? 14 : 13,
								color: isConnected ? AppColors.MINI_GREEN_ON : AppColors.WHITE
							)
						}
						.frame(maxWidth: .infinity)
						.padding(.vertical, 12)
						.background(Capsule().fill(isConnected ? AppColors.MINI_GREEN_ON.opacity(0.2) : AppColors.DARKER))
						.overlay(
							Capsule()
								.stroke(isConnected ? AppColors.MINI_GREEN_ON : AppColors.MINI_TEXT_OFF, lineWidth: 1)
						)
					}
					.buttonStyle(.plain)
					.disabled(isConnected)

					//Divider(height: 1, paddingTop: 10, paddingBottom: 10)

					// MARK: - Connection Status
					HStack {
						Circle()
							.fill(isConnected ? AppColors.MINI_GREEN_ON : AppColors.MINI_TEXT_OFF)
							.frame(width: 8, height: 8)
						CText(
							text: isConnected ? "Connected" : "Disconnected",
							size: isiPad ? 11 : 10,
							color: isConnected ? AppColors.WHITE : AppColors.GRAY_LIGHTER
						)
						Spacer()
						CText(
							text: connectedDeviceName,
							size: isiPad ? 11 : 10,
							color: AppColors.GRAY_LIGHTER
						)
					}
					.padding(.horizontal, 4)
				}
				.frame(maxWidth: .infinity)
			}
			.onAppear {
				// Auto-connect: enumerate and open MIDI sources when this view appears.
				MIDIManager.shared.start()
				MIDIManager.shared.refreshSources()
				updateConnectionStatus()

				MIDIManager.shared.onMIDIMessage = { status, note, velocity in
					// During learn mode, capture the first Note On as the pending note.
					if controlMap.learnPendingNote == nil,
					   (0x90...0x9F).contains(status & 0xF0), velocity > 0 {
						controlMap.learnPendingNote = note
					}
					MIDIMapper.shared.handle(status: status, note: note, velocity: velocity)
				}
			}
			.onDisappear {
				controlMap.learnPendingNote = nil
			}
		}
	}

	// MARK: - Helpers

	/// Returns the MIDI note bound to the given grid position, if any.
	private func boundMIDINote(for position: Int) -> UInt8? {
		controlMap.bindings.first {
			if case .playPad(let boundPosition) = $0.action {
				return boundPosition == position
			}
			return false
		}?.midiNote
	}

	private func bindControllerNote(_ midiNote: UInt8, toPosition position: Int) {
		let binding = MIDIBinding(
			midiNote: midiNote,
			action: .playPad(position: position)
		)
		MIDIControlMap.shared.set(binding)
		print("🎹 MIDI: bound note \(midiNote) → Position \(position)")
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
