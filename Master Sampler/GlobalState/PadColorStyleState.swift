//
//  PadColorStyleState.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 2/10/26.
//

import Combine
import CoreData
import Foundation

// Single source of truth for the pad color style.
// Persists the selected PadColorStyleEnum raw value via PadColorStyleEnt,
// mirroring PadThemeState/PadThemeEnt.
final class PadColorStyleState: ObservableObject {
	static let shared = PadColorStyleState()

	static let defaultColorStyle: PadColorStyleEnum = .dark

	@Published var colorStyle: PadColorStyleEnum = defaultColorStyle

	/// Guards `loadFromStore` against redundant re-publishes on repeat
	/// tab appearances when the stored value is unchanged.
	private var hasLoadedFromStore = false

	private init() {}

	// MARK: - Persistence

	private func resolveContext(_ context: NSManagedObjectContext?) -> NSManagedObjectContext {
		if let context {
			return context
		}

		return PersistenceController.shared.container.viewContext
	}

	private func fetchColorStyle(context: NSManagedObjectContext) -> PadColorStyleEnt? {
		let request = PadColorStyleEnt.fetchRequest()

		request.fetchLimit = 1

		return (try? context.fetch(request))?.first
	}

	/// Load saved color style (if any). Call once at launch before pads render,
	/// and on Settings appear.
	func loadFromStore(context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)
		var loaded: PadColorStyleEnum = Self.defaultColorStyle

		ctx.performAndWait {
			if let raw = fetchColorStyle(context: ctx)?.value,
				let parsed = PadColorStyleEnum(rawValue: raw) {
				loaded = parsed
			}
		}

		// Skip redundant publish when the stored value matches what is
		// already loaded (repeat tab appearances).
		guard !hasLoadedFromStore || loaded != colorStyle else { return }
		hasLoadedFromStore = true

		publishColorStyle(loaded)
	}

	/// Persist new color style and publish it so styled views re-render.
	func setColorStyle(_ newStyle: PadColorStyleEnum, context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)

		ctx.performAndWait {
			let stored: PadColorStyleEnt

			if let existing = fetchColorStyle(context: ctx) {
				stored = existing
			} else {
				stored = PadColorStyleEnt(context: ctx)
			}

			stored.value = newStyle.rawValue

			do {
				if ctx.hasChanges {
					try ctx.save()
				}
				print("✅ Pad color style saved/updated to: \(newStyle.rawValue)")
			} catch {
				print("❌ Failed to save/update pad color style: \(error.localizedDescription)")
			}
		}
		publishColorStyle(newStyle)
	}

	private func publishColorStyle(_ value: PadColorStyleEnum) {
		if Thread.isMainThread {
			colorStyle = value
		} else {
			DispatchQueue.main.sync {
				colorStyle = value
			}
		}
	}

	func setColorStyle(_ rawValue: String, context: NSManagedObjectContext? = nil) {
		setColorStyle(PadColorStyleEnum(rawValue: rawValue) ?? Self.defaultColorStyle, context: context)
	}
}
