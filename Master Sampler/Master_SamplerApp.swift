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
	
	// Force portrait orientation on all devices including iPad.
	@UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
	
	@State private var showSplash = true

    var body: some Scene {
        WindowGroup {
			if showSplash {
				SplashView()
					.onAppear {
						// Show splash for 4 seconds before handing off to ContentView.
						// Audio init runs async in the background (ContentView.onAppear).
						DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
							showSplash = false
						}
					}
			} else {
				ContentView()
					.environment(\.managedObjectContext, persistenceController.container.viewContext)
			}
        }
    }
}

// MARK: - AppDelegate (Portrait-only orientation)

// Forces the app to stay in portrait orientation on iPhone and iPad,
// regardless of device rotation. Satisfies App Store Connect's requirement
// to declare all iPad orientations while keeping the UI locked to portrait.
final class AppDelegate: NSObject, UIApplicationDelegate {
	func application(
		_ application: UIApplication,
		supportedInterfaceOrientationsFor window: UIWindow?
	) -> UIInterfaceOrientationMask {
		return .portrait
	}
}


struct SplashView: View {
	var appVersion: String {
		Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
	}

	var body: some View {
		ZStack {
			Image("Splash1")
				.resizable()
				.aspectRatio(contentMode: .fit)
				.frame(maxWidth: .infinity, maxHeight: .infinity)
			
			VStack {
				Spacer()
				CText(
					text: "v.\(appVersion)",
					size: 10,
					color: .white,
					weight: .regular
				)
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity)
			.padding()
		}
		.background(
			AppColors.DARKEST
		)
		.ignoresSafeArea()
	}
}
