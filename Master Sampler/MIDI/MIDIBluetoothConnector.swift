//
//  MIDIBluetoothConnector.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 20/12/26.
//

import CoreBluetooth
import CoreMIDI
import Foundation

/// Connects Bluetooth LE MIDI peripherals to CoreMIDI following Apple's
/// documented flow (MIDIBluetoothConnection.h):
/// scan via CoreBluetooth → connect → MIDIBluetoothDriverActivateAllConnections()
/// → CoreMIDI owns the link → disconnect the CoreBluetooth peripheral.
/// After activation the device appears in MIDIManager.sources like any USB source.
/// USB-C devices are unaffected — this only handles BLE transports.
final class MIDIBluetoothConnector: NSObject, ObservableObject {
	static let shared = MIDIBluetoothConnector()

	/// Standard Bluetooth LE MIDI service UUID.
	static let serviceUUID = CBUUID(string: "03B80E5A-EDE8-4B33-A751-6CE34EC4C700")

	struct DiscoveredPeripheral: Identifiable {
		let peripheral: CBPeripheral
		var name: String
		var rssi: Int

		var id: UUID { peripheral.identifier }
	}

	@Published private(set) var discovered: [DiscoveredPeripheral] = []
	@Published private(set) var activatedUUIDs: Set<UUID> = []
	@Published private(set) var isScanning = false
	@Published private(set) var managerState: CBManagerState = .unknown

	private var manager: CBCentralManager?
	private var wantScan = false

	private override init() {
		super.init()
	}

	/// Start (or resume) scanning. Creates the central manager on first call,
	/// which triggers the system Bluetooth permission prompt.
	func startScanning() {
		wantScan = true
		if manager == nil {
			manager = CBCentralManager(delegate: self, queue: DispatchQueue.main)
		} else if manager?.state == .poweredOn {
			resumeScan()
		}
	}

	func stopScanning() {
		wantScan = false
		manager?.stopScan()
		isScanning = false
	}

	/// Connect a discovered peripheral; on success it is promoted to a
	/// CoreMIDI device via MIDIBluetoothDriverActivateAllConnections().
	func connect(_ peripheral: CBPeripheral) {
		guard let manager, manager.state == .poweredOn else {
			print("❌ BluetoothMIDI: cannot connect — manager state \(String(describing: manager?.state))")
			return
		}
		print("🎹 BluetoothMIDI: connecting to '\(peripheral.name ?? "unknown")' (\(peripheral.identifier.uuidString))")
		manager.connect(peripheral)
	}

	/// Disconnect a previously activated BLE MIDI device from CoreMIDI.
	func disconnect(uuid: UUID) {
		let status = MIDIBluetoothDriverDisconnect(uuid.uuidString as CFString)
		print("🎹 BluetoothMIDI: MIDIBluetoothDriverDisconnect \(uuid.uuidString) status \(status)")
		activatedUUIDs.remove(uuid)
		MIDIManager.shared.refreshSources()
	}

	private func resumeScan() {
		guard let manager, manager.state == .poweredOn, !isScanning else { return }
		manager.scanForPeripherals(withServices: [Self.serviceUUID], options: nil)
		isScanning = true
		print("🎹 BluetoothMIDI: scanning for BLE MIDI devices")
	}
}

// MARK: - CBCentralManagerDelegate

extension MIDIBluetoothConnector: CBCentralManagerDelegate {
	func centralManagerDidUpdateState(_ central: CBCentralManager) {
		managerState = central.state
		print("🎹 BluetoothMIDI: central state \(central.state.rawValue)")

		if central.state == .poweredOn, wantScan {
			resumeScan()
		}
	}

	func centralManager(
		_ central: CBCentralManager,
		didDiscover peripheral: CBPeripheral,
		advertisementData: [String: Any],
		rssi RSSI: NSNumber
	) {
		let name = peripheral.name
			?? advertisementData[CBAdvertisementDataLocalNameKey] as? String
			?? "Unknown BLE MIDI"

		if let index = discovered.firstIndex(where: { $0.id == peripheral.identifier }) {
			discovered[index].name = name
			discovered[index].rssi = RSSI.intValue
		} else {
			discovered.append(DiscoveredPeripheral(peripheral: peripheral, name: name, rssi: RSSI.intValue))
			print("🎹 BluetoothMIDI: discovered '\(name)' (\(peripheral.identifier.uuidString)) rssi \(RSSI.intValue)")
		}
		discovered.sort { $0.rssi > $1.rssi }
	}

	func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
		let status = MIDIBluetoothDriverActivateAllConnections()
		print("🎹 BluetoothMIDI: didConnect '\(peripheral.name ?? "unknown")', activate status \(status)")

		guard status == noErr else {
			print("❌ BluetoothMIDI: MIDIBluetoothDriverActivateAllConnections failed with status \(status)")
			return
		}

		activatedUUIDs.insert(peripheral.identifier)

		// CoreMIDI now owns the connection; drop the CoreBluetooth link and
		// stop scanning (any further device is connected on demand).
		central.cancelPeripheralConnection(peripheral)
		stopScanning()

		MIDIManager.shared.refreshSources()
		DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
			MIDIManager.shared.refreshSources()
		}
	}

	func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
		print("❌ BluetoothMIDI: failed to connect to '\(peripheral.name ?? "unknown")': \(String(describing: error))")
	}

	func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
		// Also fires for the intentional cancel after activation — CoreMIDI
		// keeps the device, so just log it.
		print("🎹 BluetoothMIDI: disconnected '\(peripheral.name ?? "unknown")' error: \(String(describing: error))")
	}
}
