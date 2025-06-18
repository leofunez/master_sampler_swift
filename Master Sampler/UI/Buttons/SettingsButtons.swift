//
//  SettingsButtons.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 18/05/25.
//

import SwiftUI

struct SettingsButtons: View {
	var isEditDisabled: Bool
	
	@Binding var isEditing: Bool
	@Binding var isRepeating: Bool
	@State var editButtonColor: Color = .green
	
	var body: some View {
		VStack(alignment: .center, spacing: 0) {
			BlockTitle(text: "Repeat / Edit")
				.frame(width: 115)
			
			HStack(spacing: 5) {
				SetButton(
					text: "1/64",
					isActive: isRepeating,
					hPadding: 12,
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

				CButton(
					text: !isEditDisabled && isEditing ? "Save" : "Edit",
					size: 12,
					color: $editButtonColor,
					isOn: !isEditDisabled && isEditing,
					height: 28,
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
		.frame(width: 120)
	}
}
