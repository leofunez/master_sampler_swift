# AGENTS.md

Guidance for AI coding agents working in this repository. Keep this file short: add only non-obvious, load-bearing facts.

## Commands

```bash
# Build (only automated check — there is NO test target)
xcodebuild -project "Master Sampler.xcodeproj" -scheme "Master Sampler" \
  -destination 'generic/platform=iOS Simulator' build

# Run on device: open the project in Xcode, scheme "Master Sampler", select iPhone/iPad.
# Audio + USB MIDI cannot be verified in Simulator (0 MIDI sources there) — use a physical device.
```

- Verify every change with the build above and quote its result (`** BUILD SUCCEEDED **`).
- Do not invent `xcodebuild test` steps; no test target exists. Extract non-trivial logic into plain Swift (`Models/`, `Loaders/`, `MIDI/`) if it needs testability.
- Pre-existing noise: “Skipping duplicate build file” warnings for CoreData sources (explicit phase + synchronized folder). Ignore them.

## Project overview

Master Sampler is a native iOS drum-pad app (SwiftUI, AudioKit via SPM `upToNextMajor 5.6.5`, `Package.resolved` checked in). The user taps pads across hardware-style **devices**; each device has **banks (sets)** of sounds. **Maker** mode lets users build custom banks (Core Data). A USB MIDI controller can drive pads/banks/devices via manually learned mappings. Target deployment is **iOS 16.0** (target setting; project-level 18.2 is misleading). Portrait-locked on all devices via `AppDelegate`. Bundle ID `Leonardo-Funez.Master-Sampler`.

## Layout

```
Master Sampler.xcodeproj/   scheme "Master Sampler"; folder is PBXFileSystemSynchronizedRootGroup
Master-Sampler-Info.plist   PARTIAL plist (GENERATE_INFOPLIST_FILE=YES): fonts + audio bg mode only
Master Sampler/
  Master_SamplerApp.swift   @main, 2s splash → ContentView, Core Data injection, portrait lock
  Class/                    AudioKit layer (only place that talks to AudioKit)
  MIDI/                     CoreMIDI layer (5 files, see MIDI below)
  CoreData/                 PersistenceController + 8 entities (ModelData.xcdatamodeld)
  GlobalState/              Observable singletons persisting settings via Core Data
  Data/                     Bundled JSON: data_<dev>.json, data_<dev>[_t]_sets.json
  Sounds/<deviceRaw>/       .wav files per device (track names are file stems)
  Enums/ Loaders/ Models/ Helpers/ Extensions/
  UI/Atoms|Molecules|Organisms/   Pad variants, bank/device buttons, pad grids
  UI/Views/                 ContentView, PadsView, MakerView, DevicesView/Tablet, Settings/
  UI/Views/Settings/        Theming/ Audio/ MIDI/ Info/ (tabbed sheet)
```

## Audio (`Class/`)

- Go through this layer from views: `AudioKitEngineManager.shared` (AudioEngine+Mixer singleton), `AudioKitPlayerPool.shared`, `AudioKitPlayer` per voice. Never add AudioKit nodes in views.
- Session (`AudioKitSessionManager`): `.playback` + `.mixWithOthers`, 48 kHz, 5 ms IO buffer. No Bluetooth category option.
- Pool is round-robin polyphonic: `player(for:volume:)`, `prewarm(tracks:)` before showing a bank (first tap must never do file I/O), `clearAll()`, `stopAllNoteRepeats()`, global volume/repeat interval.
- **Switching device or bank must `clearAll()` the pool** (stale voices/dropouts otherwise) — see `PadsView` onChange handlers.
- Sound-list previews (`MakerAddView`) use separate `AudioKitPreviewPool` (LRU cap 10 tracks, async load-then-play, monophonic) — never preview through the pad pool, or long lists evict pad voices and first taps go silent.
- Pads always play note 60 at original pitch; MIDI velocity (0–127) only scales volume. Repeat mode: immediate play + `startNoteRepeat()`.
- `ContentView` runs a keep-alive tick (1.5 s silent-ish `dv14_hihat_closed_3`) because iOS drops USB-C audio sessions after ~3 s of silence. Don’t “optimize” it away without a device test.

## Built-in data

- Sounds JSON: `[SoundModel(name, text, device, volume)]`; sets JSON: `{"set_1": ["trackStem", …], …}` (`_t_` files are iPad layouts). Loaded via `SoundsLoader` (`Loaders/Loader.swift`).
- Filenames are enum-driven: `DEVICES_FILES_ENUM` / `DEVICE_SETS_FILES_ENUM` in `Enums/`. Adding a preset device needs: `DeviceModel` case + enum cases + Data JSONs + `Sounds/<raw>/` files.
- Some Data JSONs (`dv9`, `dvcl`, `dvcz`, `dvx`, `dvmt`) have no sets file / no preset grid — check before assuming a new preset device. `DeviceModel` raw values double as sound-file prefixes (`dv14_count_1`, …).

## Maker & persistence — two separate stores

- **Core Data** (`PersistenceController.shared`, entities in `CoreData/`): Maker banks (`MakerBanksEnt`), active device (`DeviceEnt`), volume/repeat/pad-theme/pad-color/background(+image) settings via `GlobalState/*.shared.loadFromStore()`.
- **UserDefaults**: MIDI mappings only — key `MIDIControlMap.bindings`, JSON `[MIDIBinding]` (`MIDIControlMap.swift:90,269-279`). Round-trip verified; `afef826` only added enum cases so old payloads still decode. Don’t move this to Core Data casually.
- Delete-app/"clean install" wipes both stores (iOS sandbox). Install-over preserves them.

## MIDI (`MIDI/`) — Learn-only mappings

- Raw CoreMIDI only: `MIDIManager` (`MIDIClientCreate`+input port, `MIDIGetNumberOfSources`), started in `ContentView.onAppear` and Settings MIDI tab; refreshed on hot-plug notifications, foreground, and tab appearance. **Bluetooth LE-MIDI** works via `BluetoothMIDIConnector` (scan BLE-MIDI service `03B80E5A-…` → connect → `MIDIBluetoothDriverActivateAllConnections()` → CoreMIDI owns the link; needs `NSBluetoothAlwaysUsageDescription`). **No Network MIDI** (would need `MIDINetworkSession` + Bonjour/local-network keys).
- **There is deliberately NO auto-mapping.** Mappings are created only by Learn mode: Settings → MIDI tab → LEARN → tap target → press controller note (`MIDILearnState` → `SettingsMIDIView` handler → `MIDIControlMap.set()` → save). Unbound notes are ignored. Do not reintroduce auto-bind/distribute-on-connect: it overwrote learned mappings on every relaunch (`feb9095` dedup + in-memory-only tracking) — that bug is why auto-map was removed.
- Actions (`MIDIAction`): `.playPad(position)` (1-based grid position, follows bank/device), `.switchDevice`, `.switchBank(letter)`, `.toggleRepeat`, `.cycleRepeatLevel`, `.cycleVolumeLevel`; CC (`handleCC`) is a stub.
- Bank semantics are device-dependent at press time (`PadsView.onSwitchBank`): preset devices select A–E direct (repeat press = no-op); Maker toggles within double-bank pairs A↔E, B↔F, C↔G, D↔H (outside pair → note’s own letter). Maker letter→Set map is explicit (A=Set 1 … H=Set 8, `BankDoubleButton.mapBanks`) — never index-lookup it.
- Counter pads: `PadCounter` observes `MIDIPadPressState`, shares its `@State` 1–4 counter between touch and MIDI, plays `<device>_count_<n>`, 5 s inactivity reset. `MIDIMapper.playPad` must skip `*_counter` tracks or the static sample double-plays.
- Known HEAD issues in detection: notify callback checks raw IDs 1|2, but SDK defines ObjectAdded=2/ObjectRemoved=**3** (unplug missed); `connectedEndpoints` dedup can wedge replug in the same run. Workaround in-app: background/foreground or reopen MIDI tab forces `refreshSources()`. Some Casio+USB-B→USB-C cables enumerate 0 sources on iOS (Keystation works) — isolate with GarageBand/Mac Audio MIDI Setup before debugging app code.

## UI structure

- `ContentView`: wallpaper/pattern/color background, `DevicesView` + `PadsView`, screen-on, keep-alive, loads all `GlobalState`, starts MIDI. Splash (2 s) delays first appear — MIDI init happens after it.
- `PadsView`: bank buttons + preset grids (`PadGrid`) or `MakerView` when device == `.maker`; owns MIDI device/bank switching closures (`setupMIDIDeviceSwitching`) and the preset position→track map. `MakerView` owns the Maker resolver (`updateMIDIPositionResolver`).
- Grid positions: iPhone 16 (8 Dynamics + 4 Base + 4 Aux), iPad 20 (12+4+4); position 17 is a `PadCounter` on preset iPad layouts and is not MIDI-mapped. Branch on `DeviceState.shared.isiPad` everywhere.
- Settings is a sheet (`SettingsButton` → `ModalSettingsView`, tabs THEMING/AUDIO/MIDI/INFO). MIDI live routing works without opening Settings; bank/device Learn capture only happens while that tab is visible.
- Pad visuals come in theme variants under `UI/Atoms/Pad/` selected by `PadThemeState`; touch goes through `Helpers/InstantTouchModifier`.

### Atomic Design — where new components go

UI follows Atomic Design. There are no separate Templates/Pages folders: `UI/Views/` doubles as both. Never create a new top-level component folder.

| Layer | Folder | Holds | Examples |
|---|---|---|---|
| Atoms | `UI/Atoms/` (+ `UI/Atoms/Pad/`) | Smallest primitives: props in, bindings/callbacks out; no grid/bank/screen knowledge | `CText`, `BankButton`, pad theme variants, `PadCounter`, `PadMaker` |
| Molecules | `UI/Molecules/` | Functional groups composed of atoms (one control/row/pair) | `BankDoubleButton`, `BanksButtons`, `DevicesButtons`, `MidiMapButton` |
| Organisms | `UI/Organisms/` | Larger regions tying components to a layout area (Dynamics/Base/Aux) | `PadGrid`, `PadGridTablet`, `BasePads`, `AuxPads` |
| Templates/Pages | `UI/Views/` (+ `Settings/<Domain>/`) | Screens/sections owning state, bindings, sheets, `GlobalState`/MIDI wiring | `ContentView`, `PadsView`, `MakerView`, `SettingsMIDIView` |

Placement rules:

- Single-purpose reusable primitive → Atoms. Composition of atoms forming one control → Molecules. Region bound to grid/device layout → Organisms. Anything owning screen state, navigation/sheets, or persistence/MIDI wiring → Views.
- Dependencies flow downward only: Views → Organisms → Molecules → Atoms. Atoms/Molecules must never reference Views/Organisms; shared logic belongs in `Class/`, `MIDI/`, `GlobalState/`, `Helpers/`, not in a higher layer.
- One component per file, named after the component (`PadCounter.swift`); the synchronized folder picks it up automatically — never edit `project.pbxproj` to add files.
- iPad variants are siblings in the same layer (`<Name>Tablet.swift`); the parent View chooses via `DeviceState.shared.isiPad`. Theme variants of a pad are separate Atom files under `UI/Atoms/Pad/`, selected by state — not new layout forks.
- Settings sections (`MidiMapPads`, `SettingsVolumeView`, …) are Views-layer screen fragments under `UI/Views/Settings/<Domain>/` even when they look reusable; their reusable rows belong in Molecules (e.g. `MidiMapButton`).
- Existing exception: `SettingsButton` (Molecule) presents the settings sheet. Don’t copy that pattern for new sheets — present from Views/Templates.

## Conventions

- Indentation: **tabs**. New files get the standard Xcode header comment, matching neighbours.
- Singletons are `*.shared` (`ObservableObject`); views observe via `@ObservedObject`/`@StateObject`; settings views call `loadFromStore()` on appear.
- Logging is `print` with emoji prefixes (🎹 MIDI, 🎧 audio, ❌ errors) — no `os.Logger`. Keep new logs in that style; they’re the on-device diagnostic.
- Keep logic out of views where practical: audio in `Class/`, MIDI mapping in `MIDI/`, persistence in `CoreData/`+`GlobalState/`, data loading in `Loaders/`.
- Don’t mix the two persistence paths (built-in JSON vs Maker Core Data vs MIDI UserDefaults).
- Commit style in history: plain messages by the owner; AI-generated commits are prefixed `ai - `. Don’t rewrite history or force-push without being asked.

## Watch out

- Simulator verifies compilation only — never MIDI detection or USB audio routing.
- `README.md`/`ENHANCE_PERFORMANCE.md` are design notes, not necessarily current implementation.
- Preserve device-switch pool clearing, keep-alive tick, and MIDI Learn persistence semantics when refactoring nearby code; verify on a physical device with a USB controller after MIDI/audio changes.
