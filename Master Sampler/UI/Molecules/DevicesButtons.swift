//
//  DevicesButtons.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 28/04/25.
//
import SwiftUI
import CoreData

struct DevicesButtons: View {
	let devices: [DeviceModel] = [.dv14, .dv5, .dv55, .dvj]
	
	@Binding var selectedDevice: DeviceModel
	@State var deviceButtonColor: Color = .orange

	var buttonWidth: CGFloat = 0
	var buttonHeight: CGFloat = 0

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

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
	
	// Background visual theme (Dark / White / Gray / Silver / Golden / Red / Army),
	// persisted via CoreData-BackgroundEnt.
	@ObservedObject private var backgroundState = BackgroundColorState.shared

	// App background image, persisted via BackgroundImageEnt.
	@ObservedObject private var backgroundImageState = BackgroundImageState.shared

	// App background pattern, persisted via BackgroundPatternEnt.
	@ObservedObject private var patternState = BackgroundPatternState.shared

	var appHasWallpaper: Bool {
		backgroundImageState.imageName != nil
	}

	var appHasPattern: Bool {
		patternState.patternName != nil
	}
	
	private var TextColor: Color {
		switch backgroundState.background{
		case .dark:
			return AppColors.BLOCK_TEXT_LIGHT
		case .gray:
			return AppColors.BLOCK_TEXT_LIGHTER
		default:
			return AppColors.BLOCK_TEXT_DARK
		}
	}
	
	func setBGColor() {
		deviceButtonColor = selectedDevice == .maker ? .green : .orange
	}
	
	var body: some View {
		HStack(spacing: isiPad ? 20 : 5) {
			// Maker
			VStack(alignment: .center, spacing: 4) {
				CText(
					text: "Customize",
					size: isiPad ? 11 : 10,
					color: (appHasWallpaper || appHasPattern) ? AppColors.WHITE : TextColor,
					weight: .bold
				)
				.padding(.horizontal, 2)
				.background(
					Rectangle()
						.fill(
							(appHasWallpaper || appHasPattern) ? AppColors.DARKEST : Color.clear
						)
				)

				DeviceButton(
					text: "Maker",
					size: isiPad ? 14 : 12,
					color: $deviceButtonColor,
					isOn: selectedDevice == .maker,
					width: buttonWidth,
					height: buttonHeight
				)
				.simultaneousGesture(
					DragGesture(minimumDistance: 0)
						.onEnded { _ in
							saveDevice(
								newDevice: "maker",
								context: viewContext
							)
							
							selectedDevice = .maker
							
							setBGColor()
						}
				)
			}
			// .Maker
			
			// Preset Devices
			VStack(alignment: .center, spacing: 4) {
				BlockTitle(text: "Preset Devices")
					.frame(width: (buttonWidth * 4) + (isiPad ? 40 : 20))
				
				HStack(spacing: isiPad ? 12 : 5) {
					ForEach(Array(devices.enumerated()), id: \.element) { index, device in
						let isSelected = selectedDevice.rawValue == device.rawValue
						
						// Button
						DeviceButton(
							text: device.rawValue,
							size: isiPad ? 14 : 12,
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
			}
			// .Preset Devices
			
			// Settings
			SettingsButton()
			// .Settings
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
