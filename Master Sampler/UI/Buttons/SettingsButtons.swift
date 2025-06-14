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
	@State var editButtonColor: Color = .green
	
	var body: some View {
		VStack(alignment: .center, spacing: 0) {
			BlockTitle(text: "Options")
				.frame(width: 115)
			
			HStack(spacing: 5) {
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

				SetButton(
					text: "...",
					isSelected: false,
					hPadding: 12
				)
			}
		}
		.frame(width: 120)
	}
}
