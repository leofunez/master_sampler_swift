//
//  Divider.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 28/09/26.
//

import SwiftUI

struct Divider: View {
	var height: CGFloat = 1
	var paddingTop: CGFloat = 40
	var paddingBottom: CGFloat = 40

	var body: some View {
		Rectangle()
			.frame(height: height)
			.foregroundColor(AppColors.DARK)
			.frame(maxWidth: .infinity)
			.padding(.top, paddingTop)
			.padding(.bottom, paddingBottom)
	}
}
