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
	let isMapMode: Bool
	let isLearning: Bool
	let isLearnMode: Bool
	let deviceColor: Color
	let isiPad: Bool
	let onTap: () -> Void
	let onDelete: (() -> Void)?

	/// Subtle pulse state for learn mode.
	@State private var pulse: Bool = false
	
	private var borderStyle: StrokeStyle {
		StrokeStyle(
			lineWidth: !isBound ? 1 : 0.5,
			dash: !isBound ? [4, 4] : []
		)
	}
	
	private var ledState: LED_STATUS_ENUM {
		if (!isBound && isLearnMode && !isLearning) {
			return .empty
		} else if (isBound) {
			return .binded
		} else if (isLearning) {
			return .waiting
		} else {
			return .off
		}
	}

	var body: some View {
		ZStack {
			LedPill(
				state: ledState
			)
			.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

			// Remove (x) button — only on bound pads when map mode AND learn mode are active
			if isBound && isMapMode && isLearnMode {
				Button(action: onDelete ?? {}) {
					Image(
						systemName: "xmark.square.fill"
					).font(
						.system(
							size: isiPad ? 18 : 16,
							weight: .bold
						)
					)
				}
				.buttonStyle(.plain)
				.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
			}
			// .Remove

			// Info
			VStack(alignment: .leading, spacing: 4) {
				CText(
					text: isLearnMode
					? (!isBound && isMapMode && isLearning ? "Waiting..." : "Tap to add")
					: (isBound ? "Pos. \(text)" : text),
					size: isiPad ? 9 : 8,
					color: isBound ? AppColors.WHITE : AppColors.GRAY_LIGHTER
				)

				// Bound MIDI note number
				if let note = boundNote, isMapMode {
					CText(
						text: "Note [\(note)]",
						size: 8,
						color: AppColors.WHITE.opacity(0.3)
					)
				}

				// Text area: sound name when bound, "tap to add" when not bound
				if isBound {
					// Sound name could go here if passed in; currently bound notes show index + note number
				} else if isMapMode && !isLearnMode {
					// Unbound slot — prompt user to tap to add a MIDI note (only when NOT learning)
					/*
					CText(
						text: "tap to add",
						size: isiPad ? 7 : 6,
						color: AppColors.GRAY_LIGHTER
					)
					*/
				} else if isMapMode && isLearning {
					// Selected for learning — show "WAITING" to make it obvious
					/*
					CText(
						text: "Waiting...",
						size: 7,
						color: AppColors.MINI_GREEN_ON
					)
					*/
				}
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
			.padding(2)
			// .Info
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.padding(6)
		.aspectRatio(1, contentMode: .fit)
		.background(
			/*
			isLearning
				? deviceColor.opacity(0.5)
				: (
					isBound
					? deviceColor.opacity(0.15)
					: Color.black.opacity(0.4)
				)
			 */
			
			AppColors.GRAY.opacity(isLearning ? 0.35 : 0.25)
		)
		.cornerRadius(4)
		.overlay(
			RoundedRectangle(cornerRadius: 4)
				.stroke(
					AppColors.GRAY.opacity(
						(!isBound && isLearnMode && !isLearning) ? 0.9 : 0.5
					),
					style: borderStyle
				)
		)
		.scaleEffect(
			isLearning ? (pulse ? 1.05 : 1.0) : 1.0,
			anchor: .center
		)
		.animation(
			isLearning
			? Animation.easeInOut(duration: 0.6).repeatForever(autoreverses: true)
			: nil,
			value: pulse
		)
		.onChange(of: isLearning) { newValue in
			pulse = newValue
		}
		.contentShape(
			Rectangle()
		)
		.onTapGesture {
			onTap()
		}
	}
}
