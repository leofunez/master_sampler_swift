//
//  BackgroundColorState.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 2/10/26.
//

import Combine
import CoreData
import Foundation
import SwiftUI

// Single source of truth for the app background color.
// Persists the selected BackgroundColorEnum raw value via BackgroundEnt,
// mirroring PadColorStyleState/PadColorStyleEnt.
final class BackgroundColorState: ObservableObject {
	static let shared = BackgroundColorState()

	static let defaultBackground: BackgroundColorEnum = .dark

	@Published var background: BackgroundColorEnum = defaultBackground

	private init() {}

	// MARK: - Persistence

	private func resolveContext(_ context: NSManagedObjectContext?) -> NSManagedObjectContext {
		if let context {
			return context
		}

		return PersistenceController.shared.container.viewContext
	}

	private func fetchBackground(context: NSManagedObjectContext) -> BackgroundEnt? {
		let request = BackgroundEnt.fetchRequest()

		request.fetchLimit = 1

		return (try? context.fetch(request))?.first
	}

	/// Load saved background (if any). Call once at launch before views render,
	/// and on Settings appear.
	func loadFromStore(context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)
		var loaded: BackgroundColorEnum = Self.defaultBackground

		ctx.performAndWait {
			if let raw = fetchBackground(context: ctx)?.value,
				let parsed = BackgroundColorEnum(rawValue: raw) {
				loaded = parsed
			}
		}

		publishBackground(loaded)
	}

	/// Persist new background and publish it so styled views re-render.
	func setBackground(_ newBackground: BackgroundColorEnum, context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)

		ctx.performAndWait {
			let stored: BackgroundEnt

			if let existing = fetchBackground(context: ctx) {
				stored = existing
			} else {
				stored = BackgroundEnt(context: ctx)
			}

			stored.value = newBackground.rawValue

			do {
				if ctx.hasChanges {
					try ctx.save()
				}
				print("✅ Background saved/updated to: \(newBackground.rawValue)")
			} catch {
				print("❌ Failed to save/update background: \(error.localizedDescription)")
			}
		}
		publishBackground(newBackground)
	}

	private func publishBackground(_ value: BackgroundColorEnum) {
		if Thread.isMainThread {
			background = value
		} else {
			DispatchQueue.main.sync {
				background = value
			}
		}
	}

	func setBackground(_ rawValue: String, context: NSManagedObjectContext? = nil) {
		setBackground(BackgroundColorEnum(rawValue: rawValue) ?? Self.defaultBackground, context: context)
	}
}

/// Resolves the app background color for a background option.
/// Pure lookup over existing AppColors constants — no Core Data or I/O,
/// safe to call from body.
func resolveBackgroundColor(_ background: BackgroundColorEnum) -> Color {
	switch background {
	case .dark:
		return AppColors.DARKEST
	case .white:
		return AppColors.WHITE_LIGHT
	case .gray:
		return AppColors.GRAY_LIGHTER
	}
}
