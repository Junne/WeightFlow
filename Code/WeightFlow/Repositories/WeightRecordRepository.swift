import Foundation
import SwiftData

/// CRUD operations on `WeightRecord`, scoped to a single `ModelContext`.
///
/// Inject via `init(context:)` — typically obtained from `@Environment(\.modelContext)`
/// in a SwiftUI view, then passed into a ViewModel.
@MainActor
final class WeightRecordRepository {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - Create

    /// Insert a new record. Persists immediately.
    @discardableResult
    func add(date: Date, weight: Double, note: String? = nil) throws -> WeightRecord {
        let record = WeightRecord(
            id: UUID(),
            date: date,
            weight: weight,
            note: note,
            createdAt: .now
        )
        context.insert(record)
        try context.save()
        return record
    }

    // MARK: - Read

    /// Most recent record by `date`, or `nil` when no records exist.
    func latest() throws -> WeightRecord? {
        var descriptor = FetchDescriptor<WeightRecord>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    /// History records, newest first.
    /// - Parameters:
    ///   - from: optional inclusive lower bound on `date`
    ///   - to:   optional inclusive upper bound on `date`
    ///   - limit: optional max number of records
    func history(
        from: Date? = nil,
        to: Date? = nil,
        limit: Int? = nil
    ) throws -> [WeightRecord] {
        var descriptor = FetchDescriptor<WeightRecord>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )

        if let from, let to {
            descriptor.predicate = #Predicate { $0.date >= from && $0.date <= to }
        } else if let from {
            descriptor.predicate = #Predicate { $0.date >= from }
        } else if let to {
            descriptor.predicate = #Predicate { $0.date <= to }
        }

        if let limit {
            descriptor.fetchLimit = limit
        }

        return try context.fetch(descriptor)
    }

    // MARK: - Update

    /// Mutate an existing record's fields in-place and persist.
    /// Used by edit-mode in the Record sheet.
    func update(_ record: WeightRecord, weight: Double, date: Date, note: String?) throws {
        record.weight = weight
        record.date = date
        record.note = note
        try context.save()
    }

// MARK: - Delete

    /// Delete a single record. Persists immediately.
    func delete(_ record: WeightRecord) throws {
        context.delete(record)
        try context.save()
    }
}