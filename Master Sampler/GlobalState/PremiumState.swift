//
//  PremiumState.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 21/08/26.
//

import Combine
import Foundation

final class PremiumState: ObservableObject {
	static let shared = PremiumState()
	
	@Published var isPremium: Bool = false
	
	private init() {}
}
