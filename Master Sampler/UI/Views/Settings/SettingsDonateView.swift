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
				CText(
					text: "¿Te gusta esta app? ❤️",
					size: isiPad ? 14 : 12,
					color: AppColors.WHITE,
				)
			}

			Text("Esta es una herramienta inspirada en los dispositivos retro que marcaron una historia increible en nuestra hermosa cultura en los 80s, 90s y principio de los 2000.\n\nNuestro objetivo es mantener esta aplicación gratuita y 100% libre de anuncios molestos para todos los productores y DJs 😌\n\nLa mejor forma de apoyar este proyecto es dejándonos una reseña de 5⭐️ y buenos comentarios en la tienda y siguiéndonos en TikTok @MasterSampler, allí subimos tutoriales, beats y novedades de la app 🚀. \n\nGracias 🧡!"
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
