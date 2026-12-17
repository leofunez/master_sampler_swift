//
//  BackgroundImageState.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 16/10/26.
//

import Combine
import CoreData
import Foundation

// Single source of truth for the app background image.
// Persists the selected Walls asset name (bg_1...bg_24) via BackgroundImageEnt,
// mirroring BackgroundColorState/BackgroundEnt. nil means color mode.
final class BackgroundImageState: ObservableObject {
	static let shared = BackgroundImageState()

	static let allImages: [String] = (1...48).map { "bg_\($0)" }

	// Shown on a genuine first install (no persisted selection yet).
	static let defaultImage: String = "bg_1"

	@Published var imageName: String? = defaultImage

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

	private func fetchImage(context: NSManagedObjectContext) -> BackgroundImageEnt? {
		let request = BackgroundImageEnt.fetchRequest()

		request.fetchLimit = 1

		return (try? context.fetch(request))?.first
	}

	/// Load saved image (if any). Call once at launch before views render,
	/// and on Settings appear.
	func loadFromStore(context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)
		var loaded: String? = nil

		ctx.performAndWait {
			if let entity = fetchImage(context: ctx) {
				// Persisted selection (or explicit clear) — only override
				// the in-memory value when an actual image name is stored.
				if let raw = entity.value, !raw.isEmpty {
					loaded = raw
				} else {
					loaded = nil
				}
			} else {
				// No persisted selection at all: first install.
				loaded = Self.defaultImage
			}
		}

		// Skip redundant publish when the stored value matches what is
		// already loaded (repeat tab appearances).
		guard !hasLoadedFromStore || loaded != imageName else { return }
		hasLoadedFromStore = true

		publishImage(loaded)
	}

	/// Persist new image and publish it so background views re-render.
	/// Stored color is left untouched; color highlights hide while set.
	func setImage(_ newImage: String, context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)

		ctx.performAndWait {
			let stored: BackgroundImageEnt

			if let existing = fetchImage(context: ctx) {
				stored = existing
			} else {
				stored = BackgroundImageEnt(context: ctx)
			}

			stored.value = newImage

			do {
				if ctx.hasChanges {
					try ctx.save()
				}
				print("✅ Background image saved/updated to: \(newImage)")
			} catch {
				print("❌ Failed to save/update background image: \(error.localizedDescription)")
			}
		}
		publishImage(newImage)
	}

	/// Clear back to color mode.
	func clear(context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)

		ctx.performAndWait {
			let stored: BackgroundImageEnt

			if let existing = fetchImage(context: ctx) {
				stored = existing
			} else {
				stored = BackgroundImageEnt(context: ctx)
			}

			stored.value = nil

			do {
				if ctx.hasChanges {
					try ctx.save()
				}
				print("✅ Background image cleared")
			} catch {
				print("❌ Failed to clear background image: \(error.localizedDescription)")
			}
		}
		publishImage(nil)
	}

	private func publishImage(_ value: String?) {
		if Thread.isMainThread {
			imageName = value
		} else {
			DispatchQueue.main.sync {
				imageName = value
			}
		}
	}
}
