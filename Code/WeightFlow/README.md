# WeightFlow

iOS weight tracking app built with **SwiftUI + SwiftData + MVVM**.

## Project Structure

```
WeightFlow/
├── App/             # @main entry, ModelContainer configuration
├── Models/          # SwiftData @Model + enums + versioned schema
├── Services/        # Stateless helpers (notification, conversion, BMI)
├── ViewModels/      # @Observable ViewModels (added per page)
└── Views/           # SwiftUI views, organized per page
```

## Requirements

- iOS 17.0+
- Xcode 15.0+

## Setup

1. Create a new Xcode iOS App project named `WeightFlow` (Interface: SwiftUI, Language: Swift).
2. Delete the auto-generated `ContentView.swift` and `<Name>App.swift`.
3. Drag all files under `Code/WeightFlow/` into the Xcode project navigator, preserving the folder structure.
4. In project settings, set **iOS Deployment Target** to `17.0`.
5. Build & run.

## Architecture Notes

- **MVVM**: `View → ViewModel → Service → SwiftData Model`.
- **SwiftData**: All persistence via `@Model` and `ModelContainer` (configured in `WeightFlowApp`).
- **VersionedSchema**: Migration scaffolding lives in `Models/Schema.swift`. Add new versions here as models evolve.
- **Unit convention**: Weights are **always stored in `kg`**. Convert to display unit via `UnitConversionService` at the presentation layer.

## Next Steps

- Implement `RecordView` (entry flow)
- Implement `HomeView` (dashboard)
- Implement `TrendView` (analytics with Swift Charts)
- Implement `HistoryView` (record list)
- Implement `SettingsView` (profile + notifications)
- Implement `CelebrationView` (post-record reward)