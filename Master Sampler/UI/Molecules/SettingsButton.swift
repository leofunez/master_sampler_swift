//
//  SettingsButton.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 26/09/26.
//

import SwiftUI

struct SettingsButton: View {
	@State var isOpen: Bool = false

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

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	var isiPhoneX: Bool {
		DeviceState.shared.isiPhoneX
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
	
	var body: some View {
		VStack(spacing: 4) {
			CText(
				text: "Settings",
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
			
			BankButton(
				isActive: isOpen,
				width: isiPad ? 70 : (isiPhoneX ? 44 : 50),
				height: isiPad ? 40 : 30,
				symbol: "ellipsis"
			)
			.simultaneousGesture(
				TapGesture()
					.onEnded { _ in
						isOpen.toggle()
					}
			)
			.sheet(isPresented: $isOpen) {
				ModalSettingsView(
					isPresented: $isOpen
				)
			}
		}
	}
}
