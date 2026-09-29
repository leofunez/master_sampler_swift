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
	var weight: FontWeight = .bold

	private var fontName: String {
		switch weight {
		case .regular:
			return "KodeMono-Bold"
		case .medium:
			return "KodeMono-Bold"
		case .bold:
			return "KodeMono-Bold"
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
	}
}

//#Preview {
//	VStack {
//		CText(text: "Hello, World!", size: 20, color: .black, weight: .regular)
//	}
//}
