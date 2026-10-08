//
//  backgroundTabsEnum.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 8/10/26.
//

import SwiftUI

enum BackgroundTabsEnum: String, CaseIterable, Identifiable {
	case darkPad  = "For Dark Pads"
	case colorPad = "For Color Pads"
	
	var id: String { self.rawValue }
}
