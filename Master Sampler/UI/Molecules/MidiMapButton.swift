//
//  MidiMapButton.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 14/12/26.
//

import SwiftUI

struct MidiMapButton: View {
	let text: String
	let isBound: Bool
	let boundNote: UInt8?
	let isLearning: Bool
	let onTap: () -> Void
	
	var body: some View {
		Button(action: onTap) {
			VStack(spacing: 2) {
				CText(
					text: text,
					size: 10,
					color: isBound ? AppColors.WHITE : AppColors.GRAY_LIGHTER
				)
				if let note = boundNote, isBound {
					CText(
						text: "Note [\(note)]",
						size: 9,
						color: AppColors.GRAY_LIGHTER
					)
				} else if isLearning {
					CText(
						text: "L?",
						size: 7,
						color: AppColors.MINI_GREEN_ON
					)
				} else {
					CText(
						text: "tap to add",
						size: 7,
						color: AppColors.GRAY_LIGHTER.opacity(0.6)
					)
				}
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity)
			.aspectRatio(1, contentMode: .fit)
			.padding(3)
			.background(
				isLearning
				? AppColors.MINI_GREEN_ON.opacity(0.35)
				: (isBound ? AppColors.MINI_GREEN_ON.opacity(0.15) : Color.black)
			)
			.cornerRadius(4)
			.overlay(
				RoundedRectangle(cornerRadius: 4)
					.stroke(
						isLearning ? AppColors.MINI_GREEN_ON : (isBound ? AppColors.MINI_GREEN_ON.opacity(0.4) : Color.clear),
						lineWidth: isLearning ? 1.5 : (isBound ? 0.5 : 0)
					)
			)
		}
		.buttonStyle(.plain)
	}
}
