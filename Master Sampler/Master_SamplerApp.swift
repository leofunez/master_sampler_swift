//
//  Master_SamplerApp.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 9/06/25.
//

import SwiftUI

@main
struct Master_SamplerApp: App {
	// MARK: CORE DATA -> Init Stack
	let persistenceController = PersistenceController.shared
	
	@State private var showSplash = true

    var body: some Scene {
        WindowGroup {
			if showSplash {
				SplashView()
					.onAppear {
						// No fixed 2 s delay: hand off to ContentView as soon as
						// the window is ready; audio init runs async in the
						// background (ContentView.onAppear).
						showSplash = false
					}
			} else {
				ContentView()
					.environment(\.managedObjectContext, persistenceController.container.viewContext)
			}
        }
    }
}


struct SplashView: View {
	var body: some View {
		ZStack {
			Image("Splash1")
				.resizable()
				.aspectRatio(contentMode: .fit)
				.frame(maxWidth: .infinity, maxHeight: .infinity)
				//.padding()
		}
		.background(
			AppColors.DARKEST
		)
		.ignoresSafeArea()
	}
}
