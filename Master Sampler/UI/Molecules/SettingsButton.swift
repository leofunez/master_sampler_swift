//
//  SettingsButton.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 26/09/26.
//

import SwiftUI

struct SettingsButton: View {
	@State var isOpen: Bool = false
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	// Background visual theme (Dark / White / Gray / Silver / Golden / Red / Army),
	// persisted via CoreData-BackgroundEnt.
	@ObservedObject private var backgroundState = BackgroundColorState.shared
	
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
		VStack(spacing: isTablet ? 10 : 2) {
			CText(
				text: "Settings",
				size: isTablet ? 14 : 10,
				color: TextColor,
				weight: .bold
			)
			
			BankButton(
				isActive: isOpen,
				width: isTablet ? 70 : 50,
				height: isTablet ? 40 : 30,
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
