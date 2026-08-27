import Foundation
import SwiftData

/// Shared in-memory `ModelContext` for SwiftUI previews.
///
/// Used as `WeightFlowPreview.context` from any preview block. Registers
/// both `WeightRecord` and `UserProfile` so it's safe to drop into any
/// preview without per-file boilerplate.
enum WeightFlowPreview {
    @MainActor static let context: ModelContext = {
        try! ModelContainer(
            for: WeightRecord.self, UserProfile.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        ).mainContext
    }()
}