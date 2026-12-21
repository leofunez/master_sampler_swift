//
//  MakerSoundRow.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 27/10/26.
//

import SwiftUI

struct MakerSoundRow: View {
	let sound: SoundModel
	let rowNumber: String
	let showDevice: Bool
	let deviceColor: Color
	let onPlay: () -> Void
	let onAdd: () -> Void

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}
	
	@State private var isPressed: Bool = false
	
	let deviceAlias: [String: String] = [
		"dv5" : "Bank 1",
		"dv14": "Bank 2",
		"dv55": "Bank 3",
		"dvj" : "Bank 4",
		"dv21": "Bank 5",
		"dvcl": "Bank 6",
		"dvcz": "Bank 7",
	]

	var body: some View {
		HStack(spacing: 15) {
			VStack {}
				.padding(.horizontal, 2)
			
			CText(
				text: rowNumber,
				size: isiPad ? 12 : 10,
				color: .white,
				weight: .regular
			)
			
			// Play button — instantTouch fires at touchesBegan,
			// same timing as the repeat Timer path.
			HStack(spacing: 15) {
				Image(systemName: "play.fill")
					.foregroundColor(.white)
					.font(.system(size: 12))
				
				if showDevice {
					CText(
						text: deviceAlias[sound.device.rawValue] ?? sound.device.rawValue,
						size: isiPad ? 12 : 10,
						color: deviceColor,
						weight: .regular
					)
				}
				
				CText(
					text: "\(sound.text)",
					size: isiPad ? 13 : 11,
					color: .white,
					weight: .regular
				)
			}
			.opacity(isPressed ? 0.7 : 1)
			.padding(.trailing, 20)
			.instantTouch(
				onBegan: {
					if !isPressed {
						onPlay()
						isPressed = true
					}
				},
				onEnded: {
					isPressed = false
				}
			)
			
			Spacer()
			
			// Add
			HStack(spacing: 5) {
				CText(
					text: "Add",
					size: isiPad ? 13 : 11,
					color: .white,
					weight: .bold
				)
				Image(systemName: "plus")
					.foregroundColor(.white)
					.font(.system(size: 10))
					.fontWeight(.bold)
			}
			.frame(minHeight: 45)
			.padding(.horizontal, 10)
			.contentShape(Rectangle())
			.onTapGesture {
				onAdd()
			}
			// .Add
		}
		.background(AppColors.DARKER)
		.cornerRadius(4)
		.onAppear {
			// Warm the preview pool so the first tap on this row plays instantly.
			AudioKitPreviewPool.shared.preload(trackName: sound.name, volume: sound.volume)
		}
	}
}
