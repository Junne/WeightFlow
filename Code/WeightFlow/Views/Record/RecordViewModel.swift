import Foundation
import Observation

/// Drives the Record sheet:
/// - holds the form (weight / date / note / tags)
/// - persists via `WeightRecordRepository` — either **insert** (new record)
///   or **update** (editing an existing record)
/// - selects a motivational quote after a successful save
@MainActor
@Observable
final class RecordViewModel {

    // MARK: - Dependencies

    private let repository: WeightRecordRepository

    // MARK: - Form state

    var weight: Double
    var date: Date = .now
    var note: String = ""
    var selectedTags: Set<QuickTag> = []

    // MARK: - Save state

    var savedRecord: WeightRecord?
    var lastError: String?

    // MARK: - Celebration

    var quote: MotivationService.Quote?

    // MARK: - Edit mode

    /// Non-nil when the sheet was opened to edit an existing record.
    /// Drives the "Update" vs "Insert" branch in `save()`.
    var editingRecord: WeightRecord?

    /// `true` when the sheet is in edit mode (existing record).
    var isEditing: Bool { editingRecord != nil }

    /// Flips to `true` once an edit save completes successfully.
    /// `RecordSheet` observes this and dismisses without showing the
    /// post-save MotivationView (edits skip the reward flow).
    var didFinishEdit: Bool = false

    // MARK: - Init

    /// New-record mode. Seeds the initial weight from the most recent record
    /// (if any), otherwise 72.5 kg as a sensible default.
    init(repository: WeightRecordRepository) {
        self.repository = repository
        if let latest = try? repository.latest() {
            self.weight = latest.weight
        } else {
            self.weight = 72.5
        }
    }

    /// Edit mode. Pre-fills the form from `editing` and remembers the
    /// reference so `save()` updates in-place.
    init(repository: WeightRecordRepository, editing: WeightRecord) {
        self.repository = repository
        self.editingRecord = editing
        self.weight = editing.weight
        self.date = editing.date
        self.note = editing.note ?? ""
    }

    // MARK: - Actions

    var canSave: Bool {
        weight >= 20 && weight <= 300
    }

    /// Persist the current form state via the repository.
    /// - In **new-record** mode: insert, then surface MotivationView.
    /// - In **edit** mode: mutate in-place, then surface MotivationView
    ///   (same reward flow as new saves).
    func save() {
        guard canSave else {
            lastError = String(
                localized: "Weight must be between 20 and 300 kg",
                defaultValue: "Weight must be between 20 and 300 kg"
            )
            return
        }

        do {
            let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
            let noteOrNil = trimmedNote.isEmpty ? nil : trimmedNote

            if let existing = editingRecord {
                try repository.update(existing, weight: weight, date: date, note: noteOrNil)
                // Edits skip the MotivationView reward flow — just signal the
                // sheet to dismiss.
                savedRecord = nil
                quote = nil
                didFinishEdit = true
            } else {
                let record = try repository.add(date: date, weight: weight, note: noteOrNil)
                savedRecord = record
            }
            lastError = nil

            // Recompute current streak from the fresh dataset so the
            // motivational quote reflects the post-save state.
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: .now)
            let recent = (try? repository.history(
                from: calendar.date(byAdding: .day, value: -60, to: today) ?? today
            )) ?? []
            let streak = StreakCalculator.current(in: recent)
            quote = MotivationService.selectQuote(streakDays: streak)
        } catch {
            lastError = "Failed to save: \(error.localizedDescription)"
        }
    }

    /// Delete the record currently being edited (no-op outside edit mode).
    func delete() {
        guard let existing = editingRecord else { return }
        do {
            try repository.delete(existing)
            savedRecord = nil   // signal sheet to close
            quote = nil
        } catch {
            lastError = "Failed to delete: \(error.localizedDescription)"
        }
    }

    /// Toggle a tag in the multi-select set.
    func toggleTag(_ tag: QuickTag) {
        if selectedTags.contains(tag) {
            selectedTags.remove(tag)
        } else {
            selectedTags.insert(tag)
        }
    }

    /// Reset transient save state — called when the sheet is dismissed.
    func reset() {
        savedRecord = nil
        quote = nil
        lastError = nil
    }
}