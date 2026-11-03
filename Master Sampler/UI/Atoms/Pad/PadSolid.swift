//
//  PadSolid.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI

struct PadSolid: View {
	var padSize: CGFloat = 100
	var padText: String
	var padIndex: String
	var padDevice: DeviceModel
	var showDeviceName: Bool = false
	var colorText: Color
	var colorRegular: Color
	var colorLight: Color
	var colorBorder: Color
	var isPressed: Bool
	
	var body: some View {
		ZStack {
			// Outer Border
			VStack {}
				.frame(maxWidth: padSize, maxHeight: padSize)
				.background(colorBorder)
			// .Outer Border
			
			// Gradient
			VStack {}
				.frame(maxWidth: padSize, maxHeight: padSize)
				.background(
					//isPressed ? colorLight : colorRegular
					RadialGradient(
						gradient: Gradient(colors: [
							colorLight,
							isPressed ? colorLight : colorRegular
						]),
						center: .center,
						startRadius: 10,
						endRadius: 70
					)
				)
				.cornerRadius(6)
				.padding(4)
			// .Gradient
			
			// Text
			VStack(alignment: .leading) {
				// Index
				CText(
					text: ".\(padIndex)",
					size: UIDevice.current.userInterfaceIdiom == .pad ? 11 : 9,
					color: colorText.opacity(0.4),
					weight: .bold
				)
				.frame(maxWidth: padSize, alignment: .leading)
				.foregroundColor(.black)
				// .Index
				
				Spacer()
				
				// Sound name
				CText(
					text: padText,
					size: UIDevice.current.userInterfaceIdiom == .pad ? 12 : 9,
					color: colorText.opacity(isPressed ? 0.6 : 1),
					weight: .bold
				)
				.frame(maxWidth: padSize, alignment: .leading)
				.foregroundColor(.black)
				// .Sound name
			}
			.padding(10)
			// .Text
		}
		.cornerRadius(8)
		.frame(maxWidth: padSize, maxHeight: padSize)
		.buttonStyle(.plain)
		.aspectRatio(1, contentMode: .fit)
	}
}
