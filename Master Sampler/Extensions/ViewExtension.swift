//
//  ViewExtension.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 11/04/25.
//

import SwiftUI

struct GlowModifier: ViewModifier {
	var color: Color
	var radius: CGFloat
	
	func body(content: Content) -> some View {
		content
			.shadow(color: color.opacity(0.6), radius: radius, x: 0, y: 0)
			.shadow(color: color.opacity(0.4), radius: radius * 1.5, x: 0, y: 0)
			.shadow(color: color.opacity(0.2), radius: radius * 2, x: 0, y: 0)
	}
}

extension View {
	func glow(color: Color = AppColors.BLUE_LIGHT, radius: CGFloat = 20) -> some View {
		self
			.overlay(self.blur(radius: radius / 4))
			.shadow(color: color.opacity(0.1), radius: radius / 9)
//			.shadow(color: color.opacity(0.5), radius: radius / 9)
//			.shadow(color: color.opacity(0.1), radius: radius / 9)
	}
	
	func glowText(
		color: Color = AppColors.BLUE_LIGHT.opacity(0.7),
		radius: CGFloat = 6
	) -> some View {
		self.modifier(GlowModifier(color: color, radius: radius))
	}
}
