//
//  LedPill.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 16/12/26.
//

import SwiftUI

enum LED_STATUS_ENUM: String, CaseIterable {
	case off     = "Off"
	case empty   = "Empty"
	case binded  = "Bound"
	case waiting = "Waiting"
	
	var color: Color {
		switch self {
		case .off:
			return Color.gray.opacity(0.45)
		case .empty:
			return AppColors.BLUE_LIGHT
		case .binded:
			return AppColors.MINI_GREEN_ON
		case .waiting:
			return AppColors.ORANGE_LIGHT
		}
	}
	
	var textLabel: String {
		self.rawValue.uppercased()
	}
}

struct LedPill: View {
	let state: LED_STATUS_ENUM
	var customLabel: String? = nil

	@State private var isPulsing = false

	private var shadowColor: Color {
		state == .off ? .clear : state.color.opacity(0.85)
	}
	
	private var shadowRadius: CGFloat {
		state == .off ? 0 : (
			(state == .waiting && isPulsing) ? 5 : 3
		)
	}
	
	private var ledOpacity: Double {
		(state == .waiting && isPulsing) ? 0.4 : 1.0
	}
	
	private var ledDot: some View {
		Circle()
			.fill(state.color)
			.frame(width: 4, height: 4)
			.shadow(color: shadowColor, radius: shadowRadius)
			.opacity(ledOpacity)
	}
	
	var body: some View {
		HStack(spacing: 6) {
			ledDot
			/*
			CText(
				text: customLabel ?? state.textLabel,
				size: 7
			)
			*/
		}
		/*
		.padding(.horizontal, 7)
		.padding(.vertical, 3)
		.background(
			RoundedRectangle(cornerRadius: 2)
				.fill(AppColors.DARKEST)
		)
		.overlay(
			RoundedRectangle(cornerRadius: 2)
				.strokeBorder(AppColors.DARKER, lineWidth: 1)
		)
		.onChange(of: state, initial: true) { _, newState in
			if newState == .WAITING {
				withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
					isPulsing = true
				}
			} else {
				withAnimation(.default) {
					isPulsing = false
				}
			}
		}
		*/
	}
}

#Preview {
	VStack(alignment: .leading, spacing: 12) {
		LedPill(state: .off)
		LedPill(state: .waiting)
		LedPill(state: .binded)
		LedPill(state: .binded, customLabel: "NOTE 36 (C1)")
	}
	.padding()
	.background(Color.black)
	.preferredColorScheme(.dark)
}
