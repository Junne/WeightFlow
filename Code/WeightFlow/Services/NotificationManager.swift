import Foundation
import UserNotifications

/// Manages the daily weight-reminder local notifications.
///
/// Features:
/// - One notification per selected weekday at the user's chosen `time`.
/// - Distinct request ID per weekday so partial updates don't disturb others.
/// - Honors `ReminderSound` (chime/bell/soft default; silent = no sound).
///
/// Usage (typically from `SettingsViewModel`):
/// ```swift
/// await NotificationManager.shared.scheduleDaily(
///     time: profile.reminderTime ?? defaultTime,
///     days: profile.reminderDays,
///     sound: profile.reminderSound
/// )
/// ```
@MainActor
final class NotificationManager {

    /// Shared singleton instance.
    static let shared = NotificationManager()

    private let center = UNUserNotificationCenter.current()

    private init() {}

    // MARK: - Authorization

    /// Request the user to allow alerts / sounds / badges.
    /// Returns `true` when authorization is granted (or provisional).
    func requestAuthorization() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    /// Current notification authorization status reported by the system.
    func authorizationStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    // MARK: - Scheduling

    /// Schedule a daily reminder at `time` for each weekday in `days`.
    /// Cancels all previously-scheduled daily reminders first.
    ///
    /// No-op (and logs) when authorization is not granted.
    func scheduleDaily(time: Date, days: Set<Weekday>, sound: ReminderSound) async {
        cancelDaily()

        let status = await authorizationStatus()
        let isAuthorized: Bool
        switch status {
        case .authorized, .provisional, .ephemeral: isAuthorized = true
        case .denied, .notDetermined:              isAuthorized = false
        @unknown default:                          isAuthorized = false
        }
        guard isAuthorized else { return }

        let components = Calendar.current.dateComponents([.hour, .minute], from: time)
        let content = makeContent(sound: sound)

        for weekday in days {
            var dateComponents = components
            dateComponents.weekday = weekday.rawValue   // 1 = Sunday … 7 = Saturday (Calendar default)
            let trigger = UNCalendarNotificationTrigger(
                dateMatching: dateComponents,
                repeats: true
            )
            let request = UNNotificationRequest(
                identifier: Self.requestID(for: weekday),
                content: content,
                trigger: trigger
            )
            try? await center.add(request)
        }
    }

    /// Cancel every scheduled daily reminder, regardless of weekday.
    func cancelDaily() {
        let ids = Weekday.allCases.map(Self.requestID(for:))
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    // MARK: - Inspection

    /// `true` when at least one daily reminder is currently scheduled.
    func hasAnyScheduledReminder() async -> Bool {
        let pending = await center.pendingNotificationRequests()
        return pending.contains { $0.identifier.hasPrefix("weightflow.daily.") }
    }

    // MARK: - Helpers

    private func makeContent(sound: ReminderSound) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = String(
            localized: "🌙 今天的体重记录时间到了",
            defaultValue: "🌙 Time to log today's weigh-in"
        )
        content.body = String(
            localized: "30 秒记录,长期好习惯",
            defaultValue: "30 seconds today, better habits tomorrow."
        )
        if sound != .silent {
            content.sound = .default
        }
        return content
    }

    private static func requestID(for weekday: Weekday) -> String {
        "weightflow.daily.\(weekday.rawValue)"
    }
}