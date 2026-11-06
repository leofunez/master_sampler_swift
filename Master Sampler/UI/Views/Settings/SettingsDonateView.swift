//
//  SettingsDonateView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import SwiftUI

struct SettingsDonateView: View {
	var isiPad: Bool {
		DeviceState.shared.isiPad
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 10) {
			HStack (alignment: .center) {
				Image(systemName: "dollarsign.circle")
					.foregroundColor(.white)
					.font(
						.system(
							size: isiPad ? 19 : 17,
							weight: .medium
						)
					)
				
				CText(
					text: "Donate",
					size: isiPad ? 14 : 12,
					color: AppColors.WHITE,
				)
			}
			
			Text(
				"¿Te gusta esta app? ❤️"
			)
			.font(.custom("KodeMono-Bold", size: 12))
			.textCase(.none)
			.foregroundColor(AppColors.WHITE)
			.lineLimit(nil)
			.multilineTextAlignment(.leading) // Centers or aligns your paragraph
			.fixedSize(horizontal: false, vertical: true)
			
			Text("Hola! Como desarrollador independiente, creé esta app en mi tiempo libre porque amo la música y nuestra hermosa cultura champetera 🎹\n\nTu donación me ayuda a pagar para mantener activa esta app, comprar café para las noches de programación y mantener la app 100% libre de anuncios molestos 😌\n\nSi no puedes donar, no te preocupes. Con solo usar la app y dejar una reseña de 5⭐️ en la tienda me ayudas muchísimo 🙏🏻\n\n@MasterSampler en TikTok."
			)
			.font(.custom("KodeMono-Medium", size: 12))
			.textCase(.none)
			.foregroundColor(AppColors.WHITE)
			.lineLimit(nil)
			.multilineTextAlignment(.leading) // Centers or aligns your paragraph
			.fixedSize(horizontal: false, vertical: true)
		}
	}
}
