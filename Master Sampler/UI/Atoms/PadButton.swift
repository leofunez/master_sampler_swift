//
//  PadButton.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 22/08/26.
//

import AudioKit
import SwiftUI

struct PadButton: View {
	var padSize: CGFloat = 100
	var padText: String
	var showDeviceName: Bool = false
	
	// 1. Change isPressed to a @Binding
	// This allows the PadButton to change the value in the parent view.
	@Binding var isPressed: Bool
	
	// State variable to hold our cancellable timer task
	// @State private var inactivityWorkItem: DispatchWorkItem?
	
	@State var padDevice: DeviceModel
	
	// Colors
	@State private var colorRegular: Color = AppColors.ORANGE
	@State private var colorLight: Color = AppColors.ORANGE_LIGHT
	@State private var colorText: Color = AppColors.DARK
	
	func setColors(
		device: DeviceModel,
		style: PadStyleModel = .main
	) {
		switch device {
		case .dv14:
			colorRegular = AppColors.GREEN
			colorLight = AppColors.GREEN_LIGHT
		case .dv5:
			colorRegular = AppColors.ORANGE
			colorLight = AppColors.ORANGE_LIGHT
		case .dv55:
			colorRegular = AppColors.WHITE
			colorLight = AppColors.WHITE_LIGHT
		case .dvj:
			colorRegular = AppColors.BLUE
			colorLight = AppColors.BLUE_LIGHT
		case .dv21:
			colorRegular = AppColors.YELLOW
			colorLight = AppColors.YELLOW_LIGHT
		case .dvcz:
			colorRegular = AppColors.RED
			colorLight = AppColors.RED_LIGHT
		case .dvcl:
			colorRegular = AppColors.PURPLE
			colorLight = AppColors.PURPLE_LIGHT
		default:
			colorRegular = AppColors.RED
			colorLight = AppColors.RED_LIGHT
		}
	}
	
	var body: some View {
		ZStack {
			// Border
			VStack {}
				.frame(maxWidth: padSize, maxHeight: padSize)
				.border(
					colorLight.opacity(0.9),
					width: 5
				)
			// .Border
			
			// Main BG Color
			VStack {}
				.frame(maxWidth: padSize, maxHeight: padSize)
				.background(
					//isPressed ? colorLight : colorRegular
					RadialGradient(
						gradient: Gradient(colors: [
							colorLight, isPressed ? colorLight : colorRegular
						]),
						center: .center,
						startRadius: 10,
						endRadius: 70
					)
				)
				.cornerRadius(6)
				.padding(2)
			// .Main BG Color
			
			// Pad Text
			VStack(alignment: .leading) {
				if showDeviceName {
					let deviceName = padDevice.rawValue == "reggae"
					? "classic_urban"
					: padDevice.rawValue
					
					CText(
						text: "_\(deviceName)",
						size: UIDevice.current.userInterfaceIdiom == .pad ? 11 : 9,
						color: colorText.opacity(0.2),
						weight: .bold
					)
					.frame(maxWidth: padSize, alignment: .leading)
					.foregroundColor(.black)
				}
				
				Spacer()
				
				CText(
					text: padText,
					size: UIDevice.current.userInterfaceIdiom == .pad ? 12 : 9,
					color: colorText.opacity(isPressed ? 0.6 : 1),
					weight: .bold
				)
				.frame(maxWidth: padSize, alignment: .leading)
				.foregroundColor(.black)
			}
			.padding(.horizontal, 15)
			.padding(.vertical, 15)
			// .Pad Text
		}
		.cornerRadius(8)
		.frame(maxWidth: padSize, maxHeight: padSize)
		.buttonStyle(.plain)
		.aspectRatio(1, contentMode: .fit)
		.onAppear() {
			setColors(device: padDevice)
		}
		.onChange(of: padDevice) { _ in
			setColors(device: padDevice)
		}
		// 2. Add the .onChange modifier to track the isPressed state
		.onChange(of: isPressed) { pressed in
			// Always cancel the previous work item
			// inactivityWorkItem?.cancel()
			
			// If the button is pressed, schedule a new work item to turn it off
			if pressed {
				let workItem = DispatchWorkItem {
					isPressed = false
				}
				
				// Store the new work item and schedule it to run after 5 seconds
				// inactivityWorkItem = workItem
				// DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: workItem)
				// isPressed = false
			}
		}
	}
}
