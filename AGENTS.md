# AGENTS.md

Guidance for AI coding agents working in this repository.

## Project overview

Master Sampler is a native iOS app (SwiftUI) that lets a user play short
sounds ("pads") across multiple hardware-style **devices**. Each device has
its own **banks** and **sounds**. Switching the active device loads that
device's sounds/banks and clears the shared audio pool. A "MAKER" feature
lets the user add their own custom sounds/banks, which are persisted with
Core Data (as opposed to the built-in sounds, which ship as bundled JSON).

- Platform: iOS, deployment target 18.2
- UI: SwiftUI
- Audio engine: [AudioKit](https://github.com/AudioKit/AudioKit) (Swift
  Package Manager dependency)
- Persistence: Core Data (`ModelData.xcdatamodeld`), used only for
  user-created ("Maker") content
- Built-in content: bundled JSON files, decoded at runtime

## Repository layout

```
Master Sampler.xcodeproj/        Xcode project (scheme: "Master Sampler")
Master Sampler/                  App source
  Master_SamplerApp.swift        @main entry point, splash screen, Core Data stack init
  Class/                         Audio engine layer (AudioKit)
    AudioKitManager.swift        Shared AudioEngine + Mixer singleton
    AudioKitPlayer.swift         Per-sound player node wrapper
    AudioKitPool.swift           Pool of players; cleared on device switch
    AudioKitSessionManager.swift AVAudioSession configuration
    Player.swift                 Playback abstraction
  CoreData/                      Core Data entities + PersistenceController
    DeviceEnt+CoreData*.swift
    MakerBanksEnt+CoreData*.swift
    PersistenceController.swift
  Data/                          Bundled JSON sound/bank data, one set per built-in device
                                  Naming: data_<deviceCode>.json (sounds),
                                  data_<deviceCode>_sets.json / _t_sets.json (bank sets)
  Enums/                         Device, action, pad-style and set enums (map to Data/ filenames)
  Extensions/                    Color/View SwiftUI extensions
  Loaders/
    Loader.swift                 SoundsLoader: decodes bundled JSON into SoundModel
  Models/                        DeviceModel, PadStyleModel, SoundModel (plain Codable structs)
  UI/                            Reusable components: Buttons/, Pads/, Text/, VolumeControl.swift
  Views/                         Top-level screens: ContentView, DevicesView(Tablet),
                                  MakerView, MakerAddView, PadsView
  Assets.xcassets, Fonts, Sounds, Preview Content(/2)   Resources
Master-Sampler-Info.plist        Extra Info.plist keys (custom fonts)
README.md                        Notes/examples on performance-optimization patterns
```

## Building & running

No CLI test target exists yet; verify changes by building.

```bash
# Build for the simulator
xcodebuild -project "Master Sampler.xcodeproj" \
  -scheme "Master Sampler" \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  build
```

Otherwise open `Master Sampler.xcodeproj` in Xcode and run the
`Master Sampler` scheme. AudioKit is resolved via Swift Package Manager
(`Package.resolved` is checked in) — Xcode/`xcodebuild` will fetch it
automatically if the local package cache is empty.

## Conventions

- Indentation uses tabs, matching the existing Swift files.
- Files start with the standard Xcode header comment (file name, project,
  author, date) — keep new files consistent with neighbors.
- Enum-driven data lookup: `Enums/devicesEnum.swift` (and the sets enums)
  map device identifiers to the JSON filenames in `Data/`; adding a new
  built-in device means adding both a JSON file and a case to the relevant
  enum(s).
- Built-in vs. user content are separate paths: built-in sounds/banks come
  from bundled JSON via `SoundsLoader`; Maker-created sounds/banks go
  through `CoreData/` (`DeviceEnt`, `MakerBanksEnt`) and
  `PersistenceController`. Don't mix the two persistence paths.
- Audio playback goes through the `Class/` layer (`AudioKitEngineManager`,
  `AudioKitPool`, `AudioKitPlayer`) rather than talking to AudioKit
  directly from views/view models.

## Things to watch out for

- Switching the active device is expected to reload that device's
  sounds/banks **and** clear the audio pool (`AudioKitPool`) — changes to
  device-switching logic should preserve that cleanup to avoid stale
  players/leaked audio nodes.
- `README.md` documents proposed performance-optimization patterns
  (async audio session setup, memory-safe player cleanup, paginated lists,
  async asset loading) — treat it as a design reference, not a 1:1
  description of the current implementation.
- There is currently no automated test target; when adding non-trivial
  logic, consider whether it can be extracted into something testable
  (e.g. plain Swift types in `Models/`, `Loaders/`) rather than only living
  in views.
