//
//  VolumeState.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 29/09/26.
//

import Combine
import CoreData
import Foundation

final class VolumeState: ObservableObject {
	static let shared = VolumeState()

	static let defaultDbValue: Float = 5.0
	static let dbRange: ClosedRange<Float> = 1...11

	@Published var dbValue: Float = defaultDbValue

	/// Guards `loadFromStore` against redundant re-publishes on repeat
	/// tab appearances when the stored value is unchanged.
	private var hasLoadedFromStore = false

	var master: Float {
		Self.dbToUnit(dbValue)
	}

	private init() {}

	// MARK: - Scale mapping

	static func dbToUnit(_ db: Float) -> Float {
		let clamped = min(max(db, dbRange.lowerBound), dbRange.upperBound)
		return (clamped - 1) / 10
	}

	static func unitToDb(_ unit: Float) -> Float {
		let clamped = min(max(unit, 0), 1)
		return (clamped * 10 + 1).rounded()
	}

	// MARK: - Persistence

	private func resolveContext(_ context: NSManagedObjectContext?) -> NSManagedObjectContext {
		if let context {
			return context
		}
		return PersistenceController.shared.container.viewContext
	}

	private func fetchVolume(context: NSManagedObjectContext) -> VolumeEnt? {
		let request = VolumeEnt.fetchRequest()
		request.fetchLimit = 1
		return (try? context.fetch(request))?.first
	}

	/// Load saved DB value (if any) and push it to the audio pool.
	/// Call once at launch before first playback, and on Settings appear.
	func loadFromStore(context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)
		var loaded: Float = Self.defaultDbValue

		ctx.performAndWait {
			loaded = fetchVolume(context: ctx)?.value ?? Self.defaultDbValue
		}

		let clamped = min(max(loaded, Self.dbRange.lowerBound), Self.dbRange.upperBound)

		// Skip redundant publish/pool push when the stored value matches
		// what is already loaded (repeat tab appearances).
		guard !hasLoadedFromStore || clamped != dbValue else { return }
		hasLoadedFromStore = true

		publishDb(clamped)
		AudioKitPlayerPool.shared.setGlobalVolume(Self.dbToUnit(clamped))
	}

	/// Persist new slider value and live-update all cached players.
	func setDb(_ newDb: Float, context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)
		let clamped = min(max(newDb, Self.dbRange.lowerBound), Self.dbRange.upperBound)
		ctx.performAndWait {
			let volume: VolumeEnt
			if let existing = fetchVolume(context: ctx) {
				volume = existing
			} else {
				volume = VolumeEnt(context: ctx)
			}
			volume.value = clamped
			do {
				if ctx.hasChanges {
					try ctx.save()
				}
				print("✅ Volume saved/updated to: \(clamped)")
			} catch {
				print("❌ Failed to save/update volume: \(error.localizedDescription)")
			}
		}
		publishDb(clamped)
		AudioKitPlayerPool.shared.setGlobalVolume(Self.dbToUnit(clamped))
	}

	private func publishDb(_ value: Float) {
		if Thread.isMainThread {
			dbValue = value
		} else {
			DispatchQueue.main.sync {
				dbValue = value
			}
		}
	}

	func setDb(_ newDb: Int, context: NSManagedObjectContext? = nil) {
		setDb(Float(newDb), context: context)
	}

	/// Advance master volume by one step, wrapping 11 → 1. Used by the
	/// learned MIDI `.cycleVolumeLevel` binding; persists via `setDb`.
	func cycleVolumeLevel(context: NSManagedObjectContext? = nil) {
		let current = Int(dbValue.rounded())
		let next = current >= Int(Self.dbRange.upperBound) ? Int(Self.dbRange.lowerBound) : current + 1
		setDb(Float(next), context: context)
	}
}
