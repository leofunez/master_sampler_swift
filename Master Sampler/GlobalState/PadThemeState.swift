//
//  PadThemeState.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//

import Combine
import CoreData
import Foundation

// Single source of truth for the pad visual theme.
// Persists the selected PadThemeEnum raw value via PadThemeEnt,
// mirroring VolumeState/VolumeEnt and RepeatState/RepeatLevelEnt.
// Pure UI state: no audio-pool push. Reads in PadButton.body stay O(1)
// (cached @Published enum, no Core Data or I/O per tap).
final class PadThemeState: ObservableObject {
	static let shared = PadThemeState()

	static let defaultTheme: PadThemeEnum = .solid

	@Published var theme: PadThemeEnum = defaultTheme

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

	private func fetchTheme(context: NSManagedObjectContext) -> PadThemeEnt? {
		let request = PadThemeEnt.fetchRequest()

		request.fetchLimit = 1

		return (try? context.fetch(request))?.first
	}

	/// Load saved theme (if any). Call once at launch before pads render,
	/// and on Settings appear.
	func loadFromStore(context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)
		var loaded: PadThemeEnum = Self.defaultTheme

		ctx.performAndWait {
			if let raw = fetchTheme(context: ctx)?.value,
				let parsed = PadThemeEnum(rawValue: raw) {
				loaded = parsed
			}
		}

		// Skip redundant publish when the stored value matches what is
		// already loaded (repeat tab appearances).
		guard !hasLoadedFromStore || loaded != theme else { return }
		hasLoadedFromStore = true

		publishTheme(loaded)
	}

	/// Persist new theme and publish it so themed views re-render.
	func setTheme(_ newTheme: PadThemeEnum, context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)

		ctx.performAndWait {
			let stored: PadThemeEnt

			if let existing = fetchTheme(context: ctx) {
				stored = existing
			} else {
				stored = PadThemeEnt(context: ctx)
			}

			stored.value = newTheme.rawValue

			do {
				if ctx.hasChanges {
					try ctx.save()
				}

				print("✅ Pad theme saved/updated to: \(newTheme.rawValue)")
			} catch {
				print("❌ Failed to save/update pad theme: \(error.localizedDescription)")
			}
		}
		publishTheme(newTheme)
	}

	private func publishTheme(_ value: PadThemeEnum) {
		if Thread.isMainThread {
			theme = value
		} else {
			DispatchQueue.main.sync {
				theme = value
			}
		}
	}

	func setTheme(_ rawValue: String, context: NSManagedObjectContext? = nil) {
		setTheme(
			PadThemeEnum(
				rawValue: rawValue
			) ?? Self.defaultTheme,
			context: context
		)
	}
}
