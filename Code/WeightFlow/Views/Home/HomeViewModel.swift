import Foundation
import Observation
import SwiftUI

/// ViewModel backing HomeView. Reads from SwiftData via injected repositories,
/// following the same MVVM-with-explicit-`refresh()` shape as `TrendViewModel`.
///
/// Refresh from the view on appear and after the record sheet dismisses.
@MainActor
@Observable
final class HomeViewModel {

    // MARK: - Dependencies

    private let recordRepository: WeightRecordRepository
    private let profileRepository: UserProfileRepository

    // MARK: - Profile-driven state

    private(set) var userName: String = "there"
    private(set) var weightUnit: WeightUnit = .kg
    private(set) var startingWeightKg: Double?
    private(set) var targetWeightKg: Double?

    // MARK: - Record-driven state

    private(set) var hasAnyRecord: Bool = false
    private(set) var currentWeightKg: Double = 0
    private(set) var yesterdayWeightKg: Double?
    /// Most recent 30 records, oldest → newest, with their actual dates.
    private(set) var trendPoints: [ChartPoint] = []
    /// Current streak: consecutive calendar days with a record, ending today
    /// (or yesterday if today isn't recorded yet).
    private(set) var streakDays: Int = 0

    // MARK: - Init

    init(
        recordRepository: WeightRecordRepository,
        profileRepository: UserProfileRepository
    ) {
        self.recordRepository = recordRepository
        self.profileRepository = profileRepository
        refresh()
    }

    // MARK: - Refresh

    /// Re-read profile + records from SwiftData. Safe to call repeatedly.
    func refresh() {
        do {
            let profile = try profileRepository.fetchOrCreate()
            let raw = (profile.name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            userName = raw.isEmpty ? "there" : raw
            weightUnit = profile.weightUnit
            startingWeightKg = profile.startingWeight
            targetWeightKg = profile.targetWeight
        } catch {
            // Leave profile fields at their defaults on error.
            print("[Home] profile fetch failed: \(error)")
        }

        do {
            guard let latest = try recordRepository.latest() else {
                hasAnyRecord = false
                currentWeightKg = 0
                yesterdayWeightKg = nil
                trendPoints = []
                streakDays = 0
                return
            }

            hasAnyRecord = true
            currentWeightKg = latest.weight

            // Fetch the last 31 days so we can resolve yesterday and 30 trend points.
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: .now)
            let yesterdayStart = calendar.date(byAdding: .day, value: -1, to: today) ?? today

            guard let thirtyOneDaysAgo = calendar.date(byAdding: .day, value: -31, to: today) else {
                trendPoints = []
                yesterdayWeightKg = nil
                streakDays = 0
                return
            }

            let recent = try recordRepository.history(from: thirtyOneDaysAgo)
            // `recent` is newest-first.
            let chronological = recent.reversed()

            // Yesterday: any record whose calendar day equals yesterday.
            yesterdayWeightKg = chronological
                .first(where: { calendar.isDate($0.date, inSameDayAs: yesterdayStart) })?
                .weight

            // Trend: last 30 records by date, oldest → newest.
            // Use real record dates (not evenly-spaced offsets) so sparse data
            // plots at the right horizontal position.
            trendPoints = recent.prefix(30)
                .reversed()
                .map { ChartPoint(date: $0.date, weight: $0.weight) }

            // Streak: count consecutive days ending today (fall back to yesterday).
            streakDays = StreakCalculator.current(in: recent)
        } catch {
            print("[Home] records fetch failed: \(error)")
            hasAnyRecord = false
            currentWeightKg = 0
            yesterdayWeightKg = nil
            trendPoints = []
            streakDays = 0
        }
    }

    // MARK: - Derived (read-only)

    var greetingTime: GreetingTime {
        GreetingTime.current()
    }

    /// First letter of the user's name (or "?" if unset) — used by the
    /// avatar circle in `HomeAppBar`.
    var userInitial: String {
        let trimmed = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.first.map { String($0).uppercased() } ?? "?"
    }

    var greetingSubtitle: LocalizedStringKey {
        if hasAnyRecord {
            "Keep going, you are making progress"
        } else {
            "Record your first weight to get started"
        }
    }

    var hasGoal: Bool {
        startingWeightKg != nil && targetWeightKg != nil
    }

    /// Today's change vs yesterday. nil when within tolerance (no pill rendered).
    var dailyDeltaKg: Double? {
        guard let yesterdayWeightKg else { return nil }
        let delta = currentWeightKg - yesterdayWeightKg
        return abs(delta) > 0.05 ? delta : nil
    }

    var trendWeightsKg: [Double] {
        trendPoints.map(\.weight)
    }

    var thirtyDayAverageKg: Double {
        guard !trendPoints.isEmpty else { return 0 }
        return trendPoints.map(\.weight).reduce(0, +) / Double(trendPoints.count)
    }

    /// Trend delta from oldest to newest (negative = loss).
    var thirtyDayDeltaKg: Double {
        guard let first = trendPoints.first?.weight,
              let last = trendPoints.last?.weight else { return 0 }
        return last - first
    }

    /// Progress 0...1 from starting weight toward target. 0 when goal isn't set.
    var goalProgress: Double {
        guard let startingWeightKg, let targetWeightKg else { return 0 }
        let totalChange = startingWeightKg - targetWeightKg
        guard totalChange != 0 else { return 0 }
        let progress = (startingWeightKg - currentWeightKg) / totalChange
        return max(0, min(1, progress))
    }

    var goalTitle: LocalizedStringKey {
        guard let targetWeightKg else { return "" }
        return "Lose to \(format(targetWeightKg)) \(UnitConversionService.unitLabel(weightUnit))"
    }

    var goalSubtitle: LocalizedStringKey {
        guard let targetWeightKg else { return "" }
        let remaining = currentWeightKg - targetWeightKg
        let value = format(abs(remaining))
        return "\(value) kg to go · on track"
    }

    var chartPoints: [ChartPoint] {
        trendPoints
    }

    /// Up to four axis labels anchored to evenly-spaced positions in the trend.
    /// Returns 1, 2, 3, or 4 entries depending on record count.
    var chartDateLabels: [String] {
        guard !trendPoints.isEmpty else { return [] }
        let formatter = DateFormatters.shortMonthDay
        let count = trendPoints.count
        let indices: [Int]
        switch count {
        case 1: indices = [0]
        case 2: indices = [0, 1]
        case 3: indices = [0, 1, 2]
        default: indices = [0, count / 3, (2 * count) / 3, count - 1]
        }
        return indices.map { formatter.string(from: trendPoints[$0].date) }
    }

    // MARK: - Helpers

    private func format(_ kg: Double) -> String {
        let display = UnitConversionService.toDisplay(weightKg: kg, unit: weightUnit)
        return String(format: "%.1f", display)
    }
}