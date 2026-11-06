//
//  DeviceState.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 06/11/26.
//

import Foundation
import SwiftUI

final class DeviceState: ObservableObject {
	static let shared = DeviceState()

	@Published var isiPad: Bool
	@Published var isiPhoneX: Bool

	private init() {
		let idiom = UIDevice.current.userInterfaceIdiom
		let bounds = UIScreen.main.bounds.size

		isiPad = idiom == .pad
		isiPhoneX = idiom == .phone && bounds == CGSize(width: 375, height: 812)
	}
}
