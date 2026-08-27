import Foundation
import SwiftData

/// A single weight measurement.
/// **Weight is always stored in `kg`** — convert to display unit at the presentation layer
/// via `UnitConversionService`.
@Model
final class WeightRecord {
    @Attribute(.unique) var id: UUID
    var date: Date
    var weight: Double              // kg
    var note: String?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        date: Date = .now,
        weight: Double,
        note: String? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.date = date
        self.weight = weight
        self.note = note
        self.createdAt = createdAt
    }
}