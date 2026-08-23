# Project Overview
A low latency, high-performance SwiftUI Drum Pad application for iOS 16+. The applicatio must provide instant audio feedback when pads are tapped, support multi-touch playing, and use AudioKit as a sound engine.


# Important Caveats
- **NEVER** modify the folder structure directly at least I ask you.
- All ObservableObject files should be placed on GlobalState folder
- All colors should be added in AppColors struct in Colors.swift file as a static let. The format for colors should be like `Color(hex: "#232935")`.
- **DON'T ADD** comments when you finish a feature.
- **ASK** if you need to create or delete a file


# UI & State Management
- **Layout Framework**: Use adaptive lazy grids (LazyVGrid) or structured stack math for clean padding, adhering to the 8pt spatial grid system.
<!--
##View Architecture: Atomic Design Structure
Organize the `Views/` directory strictly following Atomic Design principles. Lower levels must never import or depend on higher levels (e.g., an Atom cannot reference a Molecule).

*   **Atoms (Base Elements)**: Smallest, indivisible UI components. Totally generic, containing zero business logic or domain context.
    *   *Examples*: `PadBackground.swift`, `WaveformLabel.swift`, `CustomKnob.swift`.
    *   *Path*: `Sources/Views/Atoms/`
*   **Molecules (Component Groups)**: Simple combinations of atoms bonded together. They represent specific modular units but remain mostly reusable.
    *   *Examples*: `PadCell.swift` (combines background, label, and custom touch action), `KnobParameterGroup.swift`.
    *   *Path*: `Sources/Views/Molecules/`
*   **Organisms (Functional Blocks)**: Complex UI groups composed of molecules and/or atoms. This is the first layer where domain/business logic injection is acceptable via the state engine.
    *   *Examples*: `DrumPadGrid.swift` (contains multiple `PadCell` instances and interacts with `DrumPadEngine`), `MixerPanel.swift`.
    *   *Path*: `Sources/Views/Organisms/`
*   **Templates (Layout Outlines)**: Concrete layout frameworks that define how organisms sit on the canvas. They accept dynamic data but contain no styled content themselves (use placeholders/content closures).
    *   *Examples*: `SplitScreenLayout.swift`, `DashboardTemplate.swift`.
    *   *Path*: `Sources/Views/Templates/`
*   **Pages (Screen Instances)**: Specific view instances where templates are injected with true local state and live components. This is what the main App file presents.
    *   *Examples*: `MainDrumPadPage.swift`, `SettingsPage.swift`.
    *   *Path*: `Sources/Views/Pages/`

-->

# Database
This project use Core Data as a database


# Audio files
This project only use .mp3 for all samples audio files.


# Build Requirements
- **Targets**: iOS 16+ / Xcode 25.0+
- **Swift Version**: Swift 6.3.2
