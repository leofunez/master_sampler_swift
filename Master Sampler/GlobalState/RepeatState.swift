//
//  RepeatState.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 21/08/26.
//

import Combine
import CoreData
import Foundation

// RepeatEditButtons is the only writer of isRepeating; any view that needs the
// value, most notably Pad/PadMaker, reads it directly from here.
// Repeat level (slider 0...10 -> interval seconds) persists via RepeatLevelEnt,
// mirroring VolumeState/VolumeEnt. Audio hot path stays O(1): the interval is
// pushed to the pool once per change, never fetched per play.
final class RepeatState: ObservableObject {
	static let shared = RepeatState()

	@Published var isRepeating: Bool = false

	static let defaultLevel: Float = 5.0
	static let levelRange: ClosedRange<Float> = 0...10

	@Published var level: Float = defaultLevel

	/// Guards `loadFromStore` against redundant re-publishes on repeat
	/// tab appearances when the stored value is unchanged.
	private var hasLoadedFromStore = false

	var interval: TimeInterval {
		Self.levelToInterval(level)
	}

	private init() {}

	// MARK: Intervals
	/// Slider level 0...10 -> repeat interval seconds.
	/// 00 -> 0.09, 01 -> 0.08, 02 -> 0.07, 03 -> 0.065, 04 -> 0.06,
	/// 05 -> 0.055, 06 -> 0.05, 07 -> 0.045, 08 -> 0.04, 09 -> 0.035, 10 -> 0.03
	static let intervals: [TimeInterval] = [
		0.09, 0.08, 0.07, 0.065, 0.06, 0.055, 0.05, 0.045, 0.04, 0.035, 0.03
	]

	static func levelToInterval(_ level: Float) -> TimeInterval {
		let clamped = min(max(level.rounded(), levelRange.lowerBound), levelRange.upperBound)
		return intervals[Int(clamped)]
	}

	static func intervalToLevel(_ interval: TimeInterval) -> Float {
		var best: Int = Int(defaultLevel)
		var bestDistance = TimeInterval.greatestFiniteMagnitude
		for (index, candidate) in intervals.enumerated() {
			let distance = abs(candidate - interval)
			if distance < bestDistance {
				bestDistance = distance
				best = index
			}
		}
		return Float(best)
	}

	// MARK: Persistence
	private func resolveContext(_ context: NSManagedObjectContext?) -> NSManagedObjectContext {
		if let context {
			return context
		}
		return PersistenceController.shared.container.viewContext
	}

	private func fetchRepeatLevel(context: NSManagedObjectContext) -> RepeatLevelEnt? {
		let request = RepeatLevelEnt.fetchRequest()
		request.fetchLimit = 1
		return (try? context.fetch(request))?.first
	}

	/// Load saved level (if any) and push its interval to the audio pool.
	/// Call once at launch before first repeat, and on Settings appear.
	func loadFromStore(context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)
		var loaded: Float = Self.defaultLevel

		ctx.performAndWait {
			loaded = fetchRepeatLevel(context: ctx)?.value ?? Self.defaultLevel
		}

		let clamped = min(max(loaded, Self.levelRange.lowerBound), Self.levelRange.upperBound)

		// Skip redundant publish/pool push when the stored value matches
		// what is already loaded (repeat tab appearances).
		guard !hasLoadedFromStore || clamped != level else { return }
		hasLoadedFromStore = true

		publishLevel(clamped)
		AudioKitPlayerPool.shared.setGlobalRepeatInterval(Self.levelToInterval(clamped))
	}

	/// Persist new slider level and live-update all cached players.
	func setLevel(_ newLevel: Float, context: NSManagedObjectContext? = nil) {
		let ctx = resolveContext(context)
		let clamped = min(max(newLevel, Self.levelRange.lowerBound), Self.levelRange.upperBound)
		ctx.performAndWait {
			let stored: RepeatLevelEnt
			if let existing = fetchRepeatLevel(context: ctx) {
				stored = existing
			} else {
				stored = RepeatLevelEnt(context: ctx)
			}
			stored.value = clamped
			do {
				if ctx.hasChanges {
					try ctx.save()
				}
				print("✅ Repeat level saved/updated to: \(clamped)")
			} catch {
				print("❌ Failed to save/update repeat level: \(error.localizedDescription)")
			}
		}
		publishLevel(clamped)
		AudioKitPlayerPool.shared.setGlobalRepeatInterval(Self.levelToInterval(clamped))
	}

	private func publishLevel(_ value: Float) {
		if Thread.isMainThread {
			level = value
		} else {
			DispatchQueue.main.sync {
				level = value
			}
		}
	}

	func setLevel(_ newLevel: Int, context: NSManagedObjectContext? = nil) {
		setLevel(Float(newLevel), context: context)
	}

	/// Advance the repeat level by one step, wrapping 10 → 0. Used by the
	/// learned MIDI `.cycleRepeatLevel` binding; persists via `setLevel`.
	func cycleRepeatLevel(context: NSManagedObjectContext? = nil) {
		let current = Int(level.rounded())
		let next = current >= Int(Self.levelRange.upperBound) ? Int(Self.levelRange.lowerBound) : current + 1
		setLevel(Float(next), context: context)
	}
}

// HeldPadsState tracks which pads currently have a finger holding them,
// keyed by the pad's unique index string ("01"..."20"). Every Pad marks
// itself on touch-down and removes itself on the true end/cancel path
// plus onDisappear, so a pad can never stay registered as held.
//
// Pad's onBegan consults it as the second layer of the double-sound
// guard: a replay must be blocked even when isPressed was reset by a
// spurious UILongPress .cancelled while the finger is still down.
// Read on the touch hot path: plain Set + NSLock, nothing publishes from
// it (no views render from it), so no main-thread hop is needed.
final class HeldPadsState {
	static let shared = HeldPadsState()

	private let lock = NSLock()
	private var held: Set<String> = []

	private init() {}

	func markHeld(_ id: String) {
		lock.lock()
		held.insert(id)
		lock.unlock()
	}

	func markReleased(_ id: String) {
		lock.lock()
		held.remove(id)
		lock.unlock()
	}

	func isHeld(_ id: String) -> Bool {
		lock.lock()
		defer { lock.unlock() }
		return held.contains(id)
	}
}
