//
//  RepeatEditButtons.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/11/25.
//

import SwiftUI

struct RepeatEditButtons: View {
	var isEditDisabled: Bool
	var buttonWidth: CGFloat

	@Binding var isEditing: Bool
	@Binding var selectedDevice: DeviceModel

	// The owner/writer of the global repeat state — see RepeatState.swift.
	@ObservedObject private var repeatState = RepeatState.shared

	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	@State var editButtonColor: Color = .green
	@State var textLabel: String = "Repeat"
	@State var widthLabel: CGFloat = 0
	@State var widthView: CGFloat = 0
	@State var heightView: CGFloat = 0


	func setWidth() {
		textLabel = selectedDevice == .maker ? "Edit / Loop" : "Loop"
		widthView = (selectedDevice == .maker ? (buttonWidth * 2) : buttonWidth) - 5
		heightView = isiPad ? 40 : 30
	}

	var body: some View {
		VStack(alignment: .center, spacing: 6) {
			BlockTitle(text: textLabel)
				.frame(width: widthView)

			HStack(spacing: isiPad ? 12 : 5) {
				if (selectedDevice == .maker) {
					BankButton(
						text: !isEditDisabled && isEditing ? "Save" : "Edit",
						//isActive: isEditDisabled,
						isActive: isEditing,
						width: buttonWidth,
						height: heightView,
						color: isEditing ? .green : .gray
					)
					.simultaneousGesture(
						TapGesture()
							.onEnded { _ in
								if !isEditDisabled {
									isEditing.toggle()
								}
							}
					)
				}

				BankButton(
					text: "1/64",
					isActive: repeatState.isRepeating,
					width: buttonWidth,
					height: heightView,
					color: repeatState.isRepeating ? .green : .gray,
					symbol: "repeat"
				)
				.simultaneousGesture(
					DragGesture(minimumDistance: 0)
						.onChanged { _ in
							repeatState.isRepeating = true
						}
						.onEnded { _ in
							repeatState.isRepeating = false
						}
				)
				.onLongPressGesture(
					minimumDuration: 0,
					perform: {},
					onPressingChanged: { isPressing in
						if !isPressing {
							print("🆓 Repeat was unlocked!")
							repeatState.isRepeating = false
						}
					}
				)
			}
			.frame(height: heightView)
		}
		.frame(width: widthView)
		.onChange(of: selectedDevice) { _ in
			setWidth()
		}
		.onAppear(){
			setWidth()
		}
	}
}
