//
//  RepeatEditButtons.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/11/25.
//

import SwiftUI

struct RepeatEditButtons: View {
	var isEditDisabled: Bool

	@Binding var isEditing: Bool
	@Binding var isRepeating: Bool
	@Binding var selectedDevice: DeviceModel

	@State var editButtonColor: Color = .green
	@State var textLabel: String = "Repeat"
	@State var widthLabel: CGFloat = 0
	@State var widthView: CGFloat = 0

	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad

	func setWidth() {
		if (selectedDevice == .maker) {
			widthView  = isTablet ? 200 : 120
			widthLabel = isTablet ? 195 : 115
			textLabel = "Repeat / Edit"
		} else {
			widthView  = 60
			widthLabel = 50
			textLabel = "Repeat"
		}
	}

	var body: some View {
		VStack(alignment: .center, spacing: 0) {
			BlockTitle(text: textLabel)
				.frame(width: widthLabel)

			HStack(spacing: 5) {
				BankButton(
					text: "1/64",
					isActive: isRepeating,
					height: isTablet ? 48 : 30,
					hPadding: isTablet ? 28 : 12,
					color: isRepeating ? .green : .gray
				)
				.simultaneousGesture(
					DragGesture(minimumDistance: 0)
						.onChanged { _ in
							isRepeating = true
						}
						.onEnded { _ in
							isRepeating = false
						}
				)
				.onLongPressGesture(
					minimumDuration: 0,
					perform: {
						print("🆓 Repeat was unlocked!")
						isRepeating = false
					}
				)

				if (selectedDevice == .maker) {
					DeviceButton(
						text: !isEditDisabled && isEditing ? "Save" : "Edit",
						size: isTablet ? 14 : 12,
						color: $editButtonColor,
						isOn: !isEditDisabled && isEditing,
						height: isTablet ? 48 : 28,
						isDisabled: isEditDisabled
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
