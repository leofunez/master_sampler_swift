//
//  MidiConnectionStatusCard.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/12/26.
//

import SwiftUI

struct MidiConnectionStatusCard: View {
	var isConnected: Bool = false
	var isiPad: Bool = false
	var deviceName: String = ""

	var body: some View {
		// MARK: - Connection Status Card
		VStack(alignment: .leading, spacing: 8) {
			HStack(spacing: 8) {
				Circle()
					.fill(isConnected ? AppColors.MINI_GREEN_ON : AppColors.MINI_TEXT_OFF)
					.frame(width: 6, height: 6)
					.shadow(color: AppColors.MINI_GREEN_ON, radius: isConnected ? 4 : 0)

				CText(
					text: isConnected ? "Connected" : "No MIDI Device Connected",
					size: isiPad ? 12 : 11,
					color: isConnected ? AppColors.WHITE : AppColors.GRAY_LIGHTER
				)

				Spacer()
			}
			
			if isConnected {
				CText(
					text: deviceName,
					size: isiPad ? 11 : 10,
					color: AppColors.GRAY_LIGHTER
				)
			} else {
				CText(
					text: "There is no MIDI device connected to this app.",
					size: isiPad ? 10 : 9,
					color: AppColors.GRAY_LIGHTER,
					lineLimit: nil
				)
				CText(
					text: "Connect a USB-C MIDI device (keyboard, pad controller, etc.) to map its notes to pads.",
					//text: "Connect a USB-C MIDI device (keyboard, pad controller, etc.) and it will be detected automatically.",
					size: isiPad ? 10 : 9,
					color: AppColors.GRAY_LIGHTER,
					lineLimit: nil
				)
			}
		}
		.padding(16)
		.background(AppColors.DARKER)
		.cornerRadius(8)
	}
}
