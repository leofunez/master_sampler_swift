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
	@State var editButtonColor: Color = .green
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	
	var body: some View {
		VStack(alignment: .center, spacing: 0) {
			BlockTitle(text: "Repeat / Edit")
				.frame(width: isTablet ? 195 : 115)
			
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
		.frame(width: isTablet ? 200 : 120)
	}
}
