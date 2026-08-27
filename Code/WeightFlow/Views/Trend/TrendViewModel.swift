import Foundation
import Observation
import SwiftUI

/// ViewModel for the Trends page.
///
/// Owns the selected time range, fetches `WeightRecord`s for that range, and
/// exposes derived KPIs and statistics. Also reads `UserProfile` to power the
/// goal-projection callout.
@MainActor
@Observable
final class TrendViewModel {

    // MARK: - Dependencies

    private let repository: WeightRecordRepository
    private let profileRepository: UserProfileRepository

    // MARK: - User state

    var selectedRange: TrendRange = .month

    // MARK: - Data

    private(set) var records: [WeightRecord] = []
    private(set) var profile: UserProfile?

    // MARK: - Init

    init(
        repository: WeightRecordRepository,
        profileRepository: UserProfileRepository
    ) {
        self.repository = repository
        self.profileRepository = profileRepository
    }

    /// Re-fetch records for the current `selectedRange`. Call after
    /// range changes or when returning to the page after a save.
    func refresh() {
        let to = Date()
        guard let from = Calendar.current.date(byAdding: .day, value: -selectedRange.days, to: to) else {
            records = []
            profile = try? profileRepository.fetchOrCreate()
            return
        }
        records = (try? repository.history(from: from, to: to)) ?? []
        profile = try? profileRepository.fetchOrCreate()
    }

    // MARK: - Profile-derived

    var targetWeightKg: Double? { profile?.targetWeight }

    // MARK: - KPIs

    var currentWeightKg: Double? { records.first?.weight }

    var dailyDeltaKg: Double? {
        guard records.count >= 2 else { return nil }
        return records[0].weight - records[1].weight
    }

    var totalChangeKg: Double? {
        guard let first = records.last, let last = records.first else { return nil }
        return last.weight - first.weight
    }

    var totalChangePercent: Double? {
        guard let first = records.last, first.weight > 0,
              let change = totalChangeKg else { return nil }
        return abs(change) / first.weight * 100
    }

    var lowestWeightKg: Double? { records.map(\.weight).min() }
    var lowestDate: Date? { records.min(by: { $0.weight < $1.weight })?.date }

    // MARK: - Chart

    var chartPoints: [ChartPoint] {
        records.map { ChartPoint(date: $0.date, weight: $0.weight) }
    }

    /// Four axis labels evenly spaced across the range.
    var axisLabels: [String] {
        guard let first = records.last?.date, let last = records.first?.date else { return [] }
        let formatter = DateFormatters.shortMonthDay
        let totalInterval = last.timeIntervalSince(first)
        guard totalInterval > 0 else { return [formatter.string(from: last)] }
        return (0...3).map { i in
            let fraction = Double(i) / 3.0
            let date = Date(timeInterval: totalInterval * fraction, since: first)
            return formatter.string(from: date)
        }
    }

    // MARK: - Statistics

    var averageWeightKg: Double? {
        guard !records.isEmpty else { return nil }
        return records.map(\.weight).reduce(0, +) / Double(records.count)
    }

    /// Average change per week across the selected range.
    var avgWeeklyChangeKg: Double? {
        guard let first = records.last, let last = records.first else { return nil }
        let weeks = Double(selectedRange.days) / 7.0
        guard weeks > 0 else { return nil }
        return (last.weight - first.weight) / weeks
    }

    /// Fraction of days in the range that have a record (0...1).
    var loggingConsistency: Double {
        let days = selectedRange.days
        guard days > 0 else { return 0 }
        return min(1.0, Double(records.count) / Double(days))
    }

    /// Longest streak of consecutive days with a record.
    var bestStreak: Int {
        StreakCalculator.longest(in: records)
    }

    /// Which days of the current calendar week (Mon → Sun) have at least one
    /// record. Indices: 0 = Monday, 6 = Sunday.
    var weeklyLogRate: [Bool] {
        let calendar = Calendar.current
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: .now) else {
            return Array(repeating: false, count: 7)
        }
        let recordedDays = Set(records.map { calendar.startOfDay(for: $0.date) })
        return (0..<7).map { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: weekInterval.start) else {
                return false
            }
            return recordedDays.contains(day)
        }
    }

    /// Estimated weeks to reach `targetWeightKg`, computed via **linear
    /// regression** on the last 4 weeks of records (more responsive to recent
    /// trends than a window-wide average).
    ///
    /// Returns nil when no goal is set, when the trend is not heading toward
    /// the goal, or when there aren't enough points to fit a line.
    var goalProjectionWeeks: Int? {
        guard let target = targetWeightKg,
              let current = currentWeightKg,
              target < current else { return nil }

        // Use the most recent 28 days for the fit — old data shouldn't
        // dominate the projection.
        let calendar = Calendar.current
        let cutoff = calendar.date(byAdding: .day, value: -28, to: .now) ?? .now
        let recent = records.filter { $0.date >= cutoff }
        guard recent.count >= 2 else { return nil }

        // Convert (date, weight) → (daysSinceFirst, weightKg) for the fit.
        let firstDate = recent.map(\.date).min() ?? .now
        let points: [(x: Double, y: Double)] = recent.map {
            let days = $0.date.timeIntervalSince(firstDate) / 86_400
            return (x: days, y: $0.weight)
        }
        let n = Double(points.count)
        let sumX = points.reduce(0) { $0 + $1.x }
        let sumY = points.reduce(0) { $0 + $1.y }
        let sumXY = points.reduce(0) { $0 + $1.x * $1.y }
        let sumX2 = points.reduce(0) { $0 + $1.x * $1.x }

        let denom = n * sumX2 - sumX * sumX
        guard denom > 0 else { return nil }
        let slopePerDay = (n * sumXY - sumX * sumY) / denom   // kg/day, signed

        guard slopePerDay < 0 else { return nil }

        let remaining = current - target
        guard remaining > 0 else { return 0 }
        let weeks = Int((Double(remaining) / abs(slopePerDay) / 7).rounded(.up))
        return max(1, weeks)
    }
}