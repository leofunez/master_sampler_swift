//
//  PadDark.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 2/10/26.
//

import SwiftUI

struct PadDark: View {
	var padSize: CGFloat = 100
	var padText: String
	var padDevice: DeviceModel
	var showDeviceName: Bool = false
	var isPressed: Bool
	
	var body: some View {
		ZStack {
			// Main BG Color
			HStack {
				
			}
			.frame(width: padSize - 4, height: padSize - 4)
			.background(
				RadialGradient(
					gradient: Gradient(colors: [
						AppColors.PAD_DARK_LIGHT,
						isPressed ? AppColors.PAD_DARK_LIGHT : AppColors.PAD_DARK
					]),
					center: .center,
					startRadius: 10,
					endRadius: 70
				)
			)
			.cornerRadius(8)
			.overlay(
				RoundedRectangle(cornerRadius: 8)
					.strokeBorder(
						LinearGradient(
							colors: [
								AppColors.PAD_DARK_SHADOW_LIGHT,
								AppColors.PAD_DARK_SHADOW_DARK
							],
							startPoint: .topLeading,
							endPoint: .bottomTrailing
						),
						lineWidth: isPressed ? 6 : 4
					)
			)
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
						color: AppColors.PAD_DARK_TEXT,
						weight: .bold
					)
					.frame(maxWidth: padSize, alignment: .leading)
					.foregroundColor(.black)
				}
				
				Spacer()
				
				CText(
					text: padText,
					size: UIDevice.current.userInterfaceIdiom == .pad ? 12 : 9,
					color: AppColors.PAD_DARK_TEXT.opacity(isPressed ? 1 : 0.6),
					weight: .bold
				)
				.frame(maxWidth: padSize, alignment: .leading)
				.foregroundColor(.black)
			}
			.padding(10)
			// .Pad Text
		}
		.cornerRadius(8)
		.frame(maxWidth: padSize, maxHeight: padSize)
	}
}
