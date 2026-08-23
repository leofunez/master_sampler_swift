//
//  CText.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 10/04/25.
//

import SwiftUI

enum FontWeight: String, Codable {
	case regular
	case medium
	case bold
}

struct CText: View {
	var text: String
	var size: CGFloat = 12
	var color: Color = .white
	var weight: FontWeight = .regular
	
	@State private var fontName: String = "JetBrainsMono-ExtraBold"
	
	init(text: String, size: CGFloat, color: Color, weight: FontWeight) {
		self.text = text
		self.size = size
		self.color = color
		self.weight = weight

		switch weight {
		case .bold:
			fontName = "JetBrainsMono-ExtraBold"
		case .medium:
			fontName = "JetBrainsMono-Bold"
		case .regular:
			fontName = "JetBrainsMono-Medium"
		}
	}
	
	var body: some View {
		Text(text)
			.font(
				.custom(fontName, size: size)
			)
			.textCase(.uppercase)
			.foregroundColor(color)
			.lineLimit(1)
			.layoutPriority(1)
			.fixedSize()
//			.glowText()
	}
}

#Preview {
	VStack {
		CText(text: "Hello, World!", size: 20, color: .black, weight: .regular)
	}
}
