//
//  BackgroundPatternState.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 17/12/26.
//

import Combine
import CoreData
import Foundation

// Single source of truth for the app background pattern overlay.
// Persists the selected pattern asset name (pattern_1...pattern_12) via
// BackgroundPatternEnt, mirroring BackgroundImageState/BackgroundImageEnt.
// nil means no pattern. The pattern is an independent layer: it overlays
// solid colors, neon gradients and cover/wallpaper images without
// affecting those selections.
final class BackgroundPatternState: ObservableObject {
	static let shared = BackgroundPatternState()

	static let allPatterns: [String] = (1...12).map { "pattern_\($0)" }

	@Published var patternName: String? = nil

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

	private func fetchPattern(context: NSManagedObjectContext) -> BackgroundPatternEnt? {
		let request = BackgroundPatternEnt.fetchRequest()

		request.fetchLimit = 1

		return (try? context.fetch(request))?.first
	}

	/// Load saved pattern (if any). Call once at launch before views render,
	/// and on Settings appear.
	func loadFromStore(context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)
		var loaded: String? = nil

		ctx.performAndWait {
			if let entity = fetchPattern(context: ctx) {
				// Persisted selection (or explicit clear) — only override
				// the in-memory value when an actual pattern name is stored.
				if let raw = entity.value, !raw.isEmpty {
					loaded = raw
				} else {
					loaded = nil
				}
			} else {
				// No persisted selection at all: no pattern by default.
				loaded = nil
			}
		}

		// Skip redundant publish when the stored value matches what is
		// already loaded (repeat tab appearances).
		guard !hasLoadedFromStore || loaded != patternName else { return }
		hasLoadedFromStore = true

		publishPattern(loaded)
	}

	/// Persist new pattern and publish it so background views re-render.
	/// Stored color/image selections are left untouched.
	func setPattern(_ newPattern: String, context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)

		ctx.performAndWait {
			let stored: BackgroundPatternEnt

			if let existing = fetchPattern(context: ctx) {
				stored = existing
			} else {
				stored = BackgroundPatternEnt(context: ctx)
			}

			stored.value = newPattern

			do {
				if ctx.hasChanges {
					try ctx.save()
				}
				print("✅ Background pattern saved/updated to: \(newPattern)")
			} catch {
				print("❌ Failed to save/update background pattern: \(error.localizedDescription)")
			}
		}
		publishPattern(newPattern)
	}

	/// Clear the pattern overlay. Other background selections are untouched.
	func clear(context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)

		ctx.performAndWait {
			let stored: BackgroundPatternEnt

			if let existing = fetchPattern(context: ctx) {
				stored = existing
			} else {
				stored = BackgroundPatternEnt(context: ctx)
			}

			stored.value = nil

			do {
				if ctx.hasChanges {
					try ctx.save()
				}
				print("✅ Background pattern cleared")
			} catch {
				print("❌ Failed to clear background pattern: \(error.localizedDescription)")
			}
		}
		publishPattern(nil)
	}

	private func publishPattern(_ value: String?) {
		if Thread.isMainThread {
			patternName = value
		} else {
			DispatchQueue.main.sync {
				patternName = value
			}
		}
	}
}
