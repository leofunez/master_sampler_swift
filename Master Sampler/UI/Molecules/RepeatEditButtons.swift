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

	@State var editButtonColor: Color = .green
	@State var textLabel: String = "Repeat"
	@State var widthLabel: CGFloat = 0
	@State var widthView: CGFloat = 0
	@State var heightView: CGFloat = 0

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	func setWidth() {
		textLabel = selectedDevice == .maker ? "Repeat / Edit" : "Repeat"
		widthView = (selectedDevice == .maker ? (buttonWidth * 2) : buttonWidth) - 5
		heightView = isTablet ? 40 : 30
	}

	var body: some View {
		VStack(alignment: .center, spacing: isTablet ? 5 : 2) {
			BlockTitle(text: textLabel)
				.frame(width: widthView)

			HStack(spacing: isTablet ? 12 : 5) {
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

				if (selectedDevice == .maker) {
					BankButton(
						text: !isEditDisabled && isEditing ? "Save" : "Edit",
						isActive: isEditDisabled,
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
