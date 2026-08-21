//
//  RepeatState.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 21/08/26.
//

import Combine
import Foundation

// RepeatEditButtons is the only writer; any view that needs the
// value, most notably Pad/PadMaker, reads it directly from here.
final class RepeatState: ObservableObject {
	static let shared = RepeatState()

	@Published var isRepeating: Bool = false

	private init() {}
}
