//
//  MIDIManager.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 7/12/26.
//

import Foundation
import CoreMIDI
import SwiftUI

/// CoreMIDI client that discovers MIDI sources, opens input ports, and
/// dispatches incoming MIDI messages on the main queue.
///
/// All CoreMIDI work happens on a background thread (the read callback).
/// Incoming messages are immediately dispatched to the main queue so the
/// audio pool (which is main-queue-affine) can be touched safely.
final class MIDIManager: ObservableObject {
	static let shared = MIDIManager()

	private var client: MIDIClientRef = 0
	private var inputPort: MIDIPortRef = 0

	/// Currently discovered MIDI source endpoints.
	@Published private(set) var sources: [MIDIEndpointRef] = []

	/// Callback invoked on the main queue with (status, note, velocity).
	var onMIDIMessage: ((UInt8, UInt8, UInt8) -> Void)?

	/// Track which controllers have already been auto-bound, so we don't
	/// re-bind every time refreshSources() is called.
	private var autoBoundControllers: Set<String> = []

	/// Endpoints already connected to the input port, so repeat
	/// refreshSources() calls (e.g. every Settings tab appearance) don't
	/// re-connect the same sources or re-publish an unchanged list.
	private var connectedEndpoints: Set<MIDIEndpointRef> = []

	private init() {}

	/// CoreMIDI notification callback — fires when MIDI devices are added/removed.
	/// This lets the app auto-detect when a Casio or other USB-C MIDI device
	/// is plugged in after the app has already launched.
	private static let notifyCallback: @convention(c) (UnsafePointer<MIDINotification>, UnsafeMutableRawPointer?) -> Void = { (notification, refCon) in
		guard let refCon = refCon else { return }
		let manager = Unmanaged<MIDIManager>.fromOpaque(refCon).takeUnretainedValue()

		let msgID = notification.pointee.messageID
		if msgID == MIDINotificationMessageID(rawValue: 1) || msgID == MIDINotificationMessageID(rawValue: 2) { // kMIDIObjectAdded, kMIDIObjectRemoved
			DispatchQueue.main.async {
				manager.refreshSources()
			}
		}
	}

	/// Start the CoreMIDI client and open an input port. Call once at launch.
	func start() {
		guard client == 0 else { return }

		var clientRef: MIDIClientRef = 0
		let status = MIDIClientCreate("Master Sampler" as CFString, Self.notifyCallback, Unmanaged.passUnretained(self).toOpaque(), &clientRef)
		if status != noErr {
			print("❌ MIDIManager: MIDIClientCreate failed with status \(status)")
			return
		}
		client = clientRef

		var portRef: MIDIPortRef = 0
		let portStatus = MIDIInputPortCreate(
			client,
			"Master Sampler Input" as CFString,
			{ (pktList: UnsafePointer<MIDIPacketList>, srcRef: UnsafeMutableRawPointer?, refCon: UnsafeMutableRawPointer?) in
				// The 2nd parameter (srcRef) is the refCon passed to MIDIInputPortCreate.
				// The 3rd parameter (refCon) is connRefCon from MIDIPortConnectSource (nil here).
				guard let refCon = srcRef else {
					print("❌ MIDIManager: read callback received nil refCon — dropping packet")
					return
				}
				let manager = Unmanaged<MIDIManager>.fromOpaque(refCon).takeUnretainedValue()

				var packet = pktList.pointee.packet
				for _ in 0..<pktList.pointee.numPackets {
					// packet.data is a fixed 256-byte tuple; bind to its buffer directly.
					let data = Data(bytes: &packet.data, count: Int(packet.length))
					manager.parseMIDI(data: data)
					packet = MIDIPacketNext(&packet).pointee
				}
			},
			Unmanaged.passUnretained(self).toOpaque(),
			&portRef
		)
		if portStatus != noErr {
			print("❌ MIDIManager: MIDIInputPortCreate failed with status \(portStatus)")
			return
		}
		inputPort = portRef

		refreshSources()
		print("🎹 MIDIManager: started with \(sources.count) source(s)")
	}

	/// Re-scan for MIDI sources and connect each one to our input port.
	/// Call this when devices connect/disconnect or on app foreground.
	/// Automatically binds known controllers to grid positions.
	func refreshSources() {
		guard client != 0 else { return }

		let count = MIDIGetNumberOfSources()
		var newSources: [MIDIEndpointRef] = []
		for i in 0..<count {
			let ep = MIDIGetSource(i)
			newSources.append(ep)

			// Only connect/auto-bind endpoints not already connected.
			if !connectedEndpoints.contains(ep) {
				MIDIPortConnectSource(inputPort, ep, nil)
				connectedEndpoints.insert(ep)

				// Auto-bind when a new controller appears
				let name = endpointName(ep)
				if !autoBoundControllers.contains(name) {
					autoBindController(name: name, endpoint: ep)
					autoBoundControllers.insert(name)
				}
			}
		}

		// Prune endpoints that disappeared, and only publish when the
		// source list actually changed.
		connectedEndpoints.formIntersection(newSources)
		if newSources != sources {
			sources = newSources
			print("🎹 MIDIManager: \(sources.count) source(s) connected")
		}
	}

	/// Close the input port and client. Call on app termination.
	func stop() {
		if inputPort != 0 {
			MIDIPortDispose(inputPort)
			inputPort = 0
		}
		if client != 0 {
			MIDIClientDispose(client)
			client = 0
		}
		sources.removeAll()
		autoBoundControllers.removeAll()
		connectedEndpoints.removeAll()
	}

	// MARK: - Auto-bind

	/// Automatically create MIDI → position bindings for known controllers.
	private func autoBindController(name: String, endpoint: MIDIEndpointRef) {
		let lowercased = name.lowercased()

		if lowercased.contains("mpd") || lowercased.contains("akai") {
			MIDIControlMap.shared.autoBind(
				controller: "AKAI MPD218",
				noteMap: MIDIDefaultNoteMap.mpd218
			)
		} else if lowercased.contains("smc") || lowercased.contains("m-wave") || lowercased.contains("mvave") {
			MIDIControlMap.shared.autoBind(
				controller: "M-VAVE SMC-PAD",
				noteMap: MIDIDefaultNoteMap.smcPad
			)
		} else if lowercased.contains("keystation") || lowercased.contains("m-audio") || lowercased.contains("maudio") {
			MIDIControlMap.shared.autoBind(
				controller: "M-Audio Keystation",
				noteMap: MIDIDefaultNoteMap.smcPad
			)
		} else if lowercased.contains("jamjum") || lowercased.contains("jp-1") || lowercased.contains("jp1") {
			MIDIControlMap.shared.autoBind(
				controller: "JAMJUM JP-1",
				noteMap: MIDIDefaultNoteMap.jamjum
			)
		} else if lowercased.contains("session") || lowercased.contains("network") || lowercased.contains("rtp") {
			MIDIControlMap.shared.autoBind(
				controller: "Network MIDI Session",
				noteMap: MIDIDefaultNoteMap.smcPad
			)
		} else {
			// Unknown controller: distribute all grid positions to sequential
			// notes so every sound is playable immediately — no Learn mode needed.
			MIDIMapper.shared.distributeAllPositions()
			print("🎹 MIDI: unknown controller '\(name)' — distributed all positions sequentially.")
		}

		// Fill any grid positions not covered by the default note map
		// (e.g. iPad's 20 positions vs. the 16-pad default maps).
		MIDIMapper.shared.distributeAllPositions()
	}

	// MARK: - CoreMIDI read callback (runs on a background thread)
	// The callback is defined inline in start() above.

	/// Parse a raw MIDI byte array and dispatch Note On / Note Off messages.
	///
	/// A single `MIDIPacket` can contain several MIDI events packed back-to-back
	/// (e.g. a chord of 3–4 note-ons). We walk the buffer parsing each event by
	/// reading its status byte to determine message length.
	///
	/// Only Note On (0x90) and Note Off (0x80) are dispatched. Control Change,
	/// Aftertouch, Pitch Bend, Program Change, etc. are skipped — otherwise a
	/// controller sending CC or aftertouch would trigger spurious notes.
	private func parseMIDI(data: Data) {
		var offset = data.startIndex

		while offset < data.endIndex {
			guard offset + 1 < data.endIndex else { break }

			let status = data[offset]
			let command = status & 0xF0

			// Only Note On / Note Off are channel voice messages we care about.
			guard command == 0x80 || command == 0x90 else {
				// Skip non-note messages: advance past their data bytes.
				switch command {
				case 0xC0, 0xD0: // 2-byte messages
					offset += 2
				case 0xA0, 0xB0, 0xE0: // 3-byte messages
					guard offset + 2 < data.endIndex else { break }
					offset += 3
				default:
					offset += 1
				}
				continue
			}

			// 3-byte message: status + note + velocity
			guard offset + 2 < data.endIndex else { break }
			let note = data[offset + 1]
			let velocity = data[offset + 2]
			offset += 3

			// Dispatch on main queue — never touch AudioKitPool from this thread.
			DispatchQueue.main.async { [weak self] in
				self?.onMIDIMessage?(status, note, velocity)
			}
		}
	}

	/// Get the human-readable name of a MIDI endpoint.
	func endpointName(_ endpoint: MIDIEndpointRef) -> String {
		var name: Unmanaged<CFString>?
		let result = MIDIObjectGetStringProperty(endpoint, kMIDIPropertyName, &name)
		if result == noErr {
			return name?.takeRetainedValue() as String? ?? "Unknown Device"
		}
		return "Unknown Device"
	}
}
