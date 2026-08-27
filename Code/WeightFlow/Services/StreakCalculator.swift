import Foundation

/// Pure-function streak math over `[WeightRecord]`.
///
/// Both Trend (longest-ever run) and Home / Record (current run ending today)
/// previously maintained near-duplicate implementations of the same
/// "dedupe by startOfDay, walk the calendar" loop. Centralized here.
enum StreakCalculator {

    /// Longest streak of consecutive calendar days that have at least one
    /// record. Returns 0 for an empty list.
    static func longest(
        in records: [WeightRecord],
        calendar: Calendar = .current
    ) -> Int {
        let days = Set(records.map { calendar.startOfDay(for: $0.date) })
        let sorted = days.sorted()
        guard !sorted.isEmpty else { return 0 }

        var best = 1
        var current = 1
        for i in sorted.indices.dropFirst() {
            let prev = sorted[i - 1]
            let now = sorted[i]
            if let next = calendar.date(byAdding: .day, value: 1, to: prev),
               calendar.isDate(next, inSameDayAs: now) {
                current += 1
                best = max(best, current)
            } else {
                current = 1
            }
        }
        return best
    }

    /// Current streak: consecutive calendar days ending today with at least
    /// one record. If today isn't recorded yet, falls back to counting back
    /// from yesterday so an active streak is still visible pre-log.
    static func current(
        in records: [WeightRecord],
        today: Date = .now,
        calendar: Calendar = .current
    ) -> Int {
        let startOfToday = calendar.startOfDay(for: today)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: startOfToday) ?? startOfToday
        let recordedDays = Set(records.map { calendar.startOfDay(for: $0.date) })

        var streak = 0
        var cursor = recordedDays.contains(startOfToday) ? startOfToday : yesterday
        while recordedDays.contains(cursor) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }
}