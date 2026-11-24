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

			Text("Esta herramienta está inspirada en los samplers clásicos que marcaron la historia de nuestra cultura en los 80, 90 y principios de los 2000 🎹.\n\nNuestro objetivo es mantener esta app gratuita y 100% libre de anuncios para todos los productores y DJs 😌.\n\nSi te sirve para tus sesiones o beats, la mejor forma de apoyar el proyecto es dejándonos una reseña en la tienda. También puedes seguirnos en TikTok como @MasterSampler, donde subimos tutoriales, beats y novedades de la app 🚀. \n\n¡Con cariño, Leo!"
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
