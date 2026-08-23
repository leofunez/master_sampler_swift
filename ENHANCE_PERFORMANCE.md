The performance plan is written to the project. Here's a summary of the findings, ranked by impact:

1. CoreData growth bug in MakerBanksEnt (highest priority). MakerView.saveMakerSounds() always inserts a brand-new MakerBanksEnt row via NSEntityDescription.insertNewObject, never updating or deleting a prior one. Every time a user edits their Maker sounds, another row gets added permanently. loadMakerSounds() then fetches all rows with no sort descriptor and just overwrites makerSounds with whichever the loop visits last — so the "current" state is undefined and the store keeps growing forever. DevicesButtons.saveDevice already does this correctly (fetch-or-update via currentDeviceDB.first) — MakerView should follow the same pattern.

2. JSON re-decoded from scratch, every time, on the main thread. SoundsLoader.loadAllSounds() and loadSets(filename:) have no caching. Opening the Maker "Add Sound" sheet re-decodes ~10 JSON files every single time; switching devices/sets in PadsView re-decodes the relevant file every switch. A simple in-memory cache keyed by filename would eliminate repeat work entirely.

3. First-tap-pays-for-its-own-load, main thread. The current design (by necessity, from the iOS 26 fix) loads a sample into AVAudioUnitSampler on first request. Prewarming happens for pads with a fixed track, but any place lacking an .onAppear prewarm still eats the load-and-settle cost on the user's actual first tap. Worth auditing for any remaining pads/views that don't prewarm.

4. Pool cap may now be oversized. effectiveCap (120 tablet / 60 phone) was tuned back when eviction meant destroy-and-recreate — expensive. Now eviction is just a reload() on an already-attached voice, which is cheap. A smaller cap would mean less standing memory with little added eviction cost.

5. I/O buffer duration (0.00075s) is aggressive. Very low latency but higher CPU/battery draw. Worth testing whether a slightly larger buffer is imperceptible for this app's usage while easing battery drain.

6. NSLock in AudioKitPlayerPool is likely unnecessary. Every call site into the pool appears to be main-thread (SwiftUI gesture handlers). If confirmed, removing the lock drops a small but non-zero per-call overhead.

7. Dead code: Class/Player.swift. The old pre-AudioKit player class, confirmed unreferenced anywhere in the codebase — safe to delete.

8. General asset hygiene. Sounds (22MB/1023 files) and Assets.xcassets (5.7MB) are reasonably sized; no specific finding here, just worth a periodic check for unused assets as the app grows.

Nothing was changed — this is analysis only, saved to the project doc claude/master-sampler-performance-plan.md. Let me know which of these you'd like tackled first; #1 and #2 are the ones most likely to matter in practice.