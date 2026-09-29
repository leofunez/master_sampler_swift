//
//  DevicesButtons.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 28/04/25.
//
import SwiftUI
import CoreData

struct DevicesButtons: View {
	let devices: [DeviceModel] = [.maker, .dv14, .dv5, .dv55, .dvj]
	
	@Binding var selectedDevice: DeviceModel
	@State var deviceButtonColor: Color = .orange

	var buttonWidth: CGFloat = 0
	var buttonHeight: CGFloat = 0
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	// MARK: CORE DATA - Devices
	// MARK: This view has access to MOC to Save, Update and Delete
	@Environment(\.managedObjectContext) private var viewContext
	
	// MARK: Request CoreData Store
	@FetchRequest(
		entity: DeviceEnt.entity(),
		sortDescriptors: []
	) private var currentDeviceDB: FetchedResults<DeviceEnt>
	
	// MARK: Update device
	func saveDevice(newDevice: String, context: NSManagedObjectContext) {
		do {
			let device: DeviceEnt
			
			if let existing = currentDeviceDB.first {
				device = existing
			} else {
				device = DeviceEnt(context: context)
			}
			
			device.name = newDevice
			try context.save()
			print("✅ Device saved/updated to: \(newDevice)")
		} catch {
			print("❌ Failed to save/update device: \(error.localizedDescription)")
		}
	}
	// .CORE DATA
	
	func setBGColor() {
		deviceButtonColor = selectedDevice == .maker ? .green : .orange
	}
	
	var body: some View {
		HStack(spacing: isTablet ? 12 : 5) {
			ForEach(Array(devices.enumerated()), id: \.element) { index, device in
				let isSelected = selectedDevice.rawValue == device.rawValue
				
				// Button
				DeviceButton(
					text: device.rawValue,
					size: isTablet ? 14 : 12,
					//color: device.rawValue == "maker" ? .green : .orange,
					color: $deviceButtonColor,
					isOn: isSelected,
					width: buttonWidth,
					height: buttonHeight
				)
				.simultaneousGesture(
					DragGesture(minimumDistance: 0)
						.onEnded { _ in
							saveDevice(
								newDevice: device.rawValue,
								context: viewContext
							)
							
							selectedDevice = device
							
							setBGColor()
						}
				)
				// .Button
			}
		}
		.frame(maxWidth: .infinity, maxHeight: buttonHeight)
		.onAppear() {
			selectedDevice = DeviceModel(
				rawValue: currentDeviceDB.first?.name ?? "dv14"
			) ?? .dv14
			
			setBGColor()
		}
	}
}
