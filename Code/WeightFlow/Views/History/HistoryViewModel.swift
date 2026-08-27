import Foundation
import Observation

/// ViewModel for the History page.
///
/// Owns UI state (selected month, search query, active filter) and exposes
/// pure functions that derive logged-day groups, deltas, and a monthly
/// summary from the full record list passed in by the View.
///
/// **No missed-day rows.** `groups(from:)` only emits `DateGroup`s for days
/// that actually have a record; the `loggedDays / totalDays` ratio is
/// surfaced by `summary(from:)`, not by N empty placeholder rows.
@MainActor
@Observable
final class HistoryViewModel {

    // MARK: - UI state

    var selectedMonth: Date = .now
    var searchQuery: String = ""
    var activeFilter: HistoryFilter = .all
    var sortOrder: HistorySort = .newestFirst

    // MARK: - Calendar helpers

    private let calendar = Calendar.current

    func goToPrevMonth() {
        if let new = calendar.date(byAdding: .month, value: -1, to: selectedMonth) {
            selectedMonth = new
        }
    }

    func goToNextMonth() {
        if let new = calendar.date(byAdding: .month, value: 1, to: selectedMonth) {
            selectedMonth = new
        }
    }

    var monthLabel: String {
        DateFormatters.monthYear.string(from: selectedMonth)
    }

    var shortMonthLabel: String {
        DateFormatters.month.string(from: selectedMonth)
    }

    var daysInSelectedMonth: Int {
        guard let interval = calendar.dateInterval(of: .month, for: selectedMonth) else { return 30 }
        return calendar.dateComponents([.day], from: interval.start, to: interval.end).day ?? 30
    }

    // MARK: - Filtering

    /// Records inside the selected month, narrowed by `searchQuery` + `activeFilter`.
    func filteredRecords(_ allRecords: [WeightRecord]) -> [WeightRecord] {
        guard let interval = calendar.dateInterval(of: .month, for: selectedMonth) else { return [] }
        let inMonth = allRecords.filter { interval.contains($0.date) }

        var result = inMonth

        // Search
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            result = result.filter { rec in
                if let note = rec.note, note.lowercased().contains(q) { return true }
                let weightStr = String(format: "%.1f", rec.weight)
                if weightStr.contains(q) { return true }
                let dateStr = shortDateString(rec.date)
                if dateStr.lowercased().contains(q) { return true }
                return false
            }
        }

        // Filter
        switch activeFilter {
        case .all:
            break
        case .withNotes:
            result = result.filter { ($0.note?.isEmpty == false) }
        case .downDays:
            let sorted = result.sorted(by: { $0.date < $1.date })
            let downDays = computeDownDays(sorted)
            result = result.filter { downDays.contains(startOfDay($0.date)) }
        case .thisWeek:
            if let week = calendar.dateInterval(of: .weekOfYear, for: .now) {
                result = result.filter { week.contains($0.date) }
            }
        }

        return result
    }

    // MARK: - Groups

    /// One `DateGroup` per **logged day** in the selected month (newest
    /// first). Missed days are intentionally skipped — they're summarized
    /// in `summary(from:)` via `loggedDays / totalDays` instead of being
    /// rendered as empty rows.
    func groups(from allRecords: [WeightRecord]) -> [DateGroup] {
        guard let interval = calendar.dateInterval(of: .month, for: selectedMonth) else { return [] }

        let inMonth = allRecords.filter { interval.contains($0.date) }

        // Day-over-day delta in chronological order.
        let sortedAsc = inMonth.sorted(by: { $0.date < $1.date })
        var deltas: [Date: Double] = [:]
        for i in sortedAsc.indices.dropFirst() {
            let day = startOfDay(sortedAsc[i].date)
            deltas[day] = sortedAsc[i].weight - sortedAsc[i - 1].weight
        }

        // Group records by calendar day.
        let grouped = Dictionary(grouping: inMonth) { startOfDay($0.date) }

        // Build a row per logged day, ordered by the current `sortOrder`.
        let dayKeys = Array(grouped.keys)
        let sortedDays: [Date] = {
            switch sortOrder {
            case .newestFirst:
                return dayKeys.sorted(by: >)
            case .oldestFirst:
                return dayKeys.sorted(by: <)
            case .biggestChange:
                return dayKeys.sorted { lhs, rhs in
                    let l = abs(deltas[lhs] ?? 0)
                    let r = abs(deltas[rhs] ?? 0)
                    if l == r { return lhs > rhs }
                    return l > r
                }
            }
        }()

        return sortedDays.map { day in
            let recs = (grouped[day] ?? []).sorted(by: { $0.date > $1.date })
            let avg: Double? = recs.map(\.weight).reduce(0, +) / Double(recs.count)
            return DateGroup(
                date: day,
                records: recs,
                isMissed: false,
                averageKg: avg,
                deltaKg: deltas[day]
            )
        }
    }

    // MARK: - Summary

    func summary(from allRecords: [WeightRecord]) -> MonthSummary {
        guard let interval = calendar.dateInterval(of: .month, for: selectedMonth) else {
            return MonthSummary(
                monthLabel: monthLabel,
                loggedDays: 0,
                totalDays: daysInSelectedMonth,
                averageKg: 0,
                monthOverMonthKg: 0
            )
        }

        let inMonth = allRecords.filter { interval.contains($0.date) }
        let loggedDays = Set(inMonth.map { startOfDay($0.date) }).count
        let average: Double = inMonth.isEmpty
            ? 0
            : inMonth.map(\.weight).reduce(0, +) / Double(inMonth.count)

        // Month-over-month change vs previous month's average
        let prevMonth = calendar.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
        let monthOverMonth: Double
        if let prevInterval = calendar.dateInterval(of: .month, for: prevMonth) {
            let prev = allRecords.filter { prevInterval.contains($0.date) }
            let prevAvg: Double = prev.isEmpty
                ? average
                : prev.map(\.weight).reduce(0, +) / Double(prev.count)
            monthOverMonth = average - prevAvg
        } else {
            monthOverMonth = 0
        }

        return MonthSummary(
            monthLabel: monthLabel,
            loggedDays: loggedDays,
            totalDays: daysInSelectedMonth,
            averageKg: average,
            monthOverMonthKg: monthOverMonth
        )
    }

    // MARK: - Internal helpers

    private func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    private func computeDownDays(_ sorted: [WeightRecord]) -> Set<Date> {
        var down = Set<Date>()
        for i in sorted.indices.dropFirst() {
            if sorted[i].weight < sorted[i - 1].weight {
                down.insert(startOfDay(sorted[i].date))
            }
        }
        return down
    }

    private func shortDateString(_ date: Date) -> String {
        DateFormatters.shortMonthDay.string(from: date)
    }
}

// MARK: - Supporting types

struct DateGroup: Identifiable {
    /// Stable identifier = the calendar day. Using a fresh UUID here would
    /// invalidate every row on each render and defeat SwiftUI's diffing.
    var id: Date { date }
    let date: Date
    let records: [WeightRecord]
    /// Always `false` in current usage — kept for forward compatibility.
    let isMissed: Bool
    let averageKg: Double?
    let deltaKg: Double?
}

struct MonthSummary {
    let monthLabel: String
    let loggedDays: Int
    let totalDays: Int
    let averageKg: Double
    let monthOverMonthKg: Double
}