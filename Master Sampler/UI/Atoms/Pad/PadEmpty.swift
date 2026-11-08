//
//  PadEmpty.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 2/10/26.
//

import SwiftUI

struct PadEmpty: View {
	var padSize: CGFloat = 100
	var index: Int = 1
	
	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	var body: some View {
		HStack {
			VStack {
				CText(
					text: "Pad \(index)",
					size: isiPad ? 12 : 10,
					color: AppColors.GRAY_LIGHT,
					weight: .bold
				)
				
				CText(
					text: "Press to add",
					size: isiPad ? 10 : 8,
					color: AppColors.GRAY_LIGHTER,
					weight: .bold
				)
			}
		}
		.frame(minWidth: padSize - 4, minHeight: padSize - 4)
		.background(
			RoundedRectangle(cornerRadius: 6)
				.fill(AppColors.DARK.opacity(0.99))
		)
		.overlay(
			RoundedRectangle(cornerRadius: 6)
				.stroke(
					AppColors.GRAY_LIGHTER,
					style: StrokeStyle(lineWidth: 1, dash: [4, 4])
				)
		)
	}
}
