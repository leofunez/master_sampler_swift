//
//  ColorExtension.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 11/04/25.
//

import SwiftUI

extension Color {
	init(hex: String) {
		let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
		guard let rgbValue = UInt32(hex, radix: 16) else {
			self.init(.sRGB, red: 0, green: 0, blue: 0) // Default to black if invalid
			return
		}
		let red = Double((rgbValue & 0xFF0000) >> 16) / 255.0
		let green = Double((rgbValue & 0x00FF00) >> 8) / 255.0
		let blue = Double(rgbValue & 0x0000FF) / 255.0
		self.init(.sRGB, red: red, green: green, blue: blue)
	}
}
