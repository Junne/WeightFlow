import Foundation
import Observation
import UserNotifications

/// ViewModel for the Settings page.
///
/// Owns the singleton `UserProfile` (via `UserProfileRepository`) and bridges
/// user toggles to the `NotificationManager` for live local-notification
/// scheduling.
@MainActor
@Observable
final class SettingsViewModel {

    // MARK: - Dependencies

    private let profileRepository: UserProfileRepository
    private let notificationManager = NotificationManager.shared

    // MARK: - State

    var profile: UserProfile?
    var notificationAuthStatus: UNAuthorizationStatus = .notDetermined

    // Sheet presentation flags
    var showingTimePicker = false
    var showingRepeatPicker = false
    var showingSoundPicker = false
    var showingTargetWeight = false
    var showingStartingWeight = false
    var showingWeeklyLoss = false

    // MARK: - Init

    init(profileRepository: UserProfileRepository) {
        self.profileRepository = profileRepository
        loadProfile()
    }

    // MARK: - Load

    func loadProfile() {
        do {
            profile = try profileRepository.fetchOrCreate()
        } catch {
            profile = nil
        }
    }

    func refreshAuthStatus() async {
        notificationAuthStatus = await notificationManager.authorizationStatus()
    }

    // MARK: - Reminder toggle

    func setReminderEnabled(_ enabled: Bool) async {
        guard let profile else { return }
        profile.reminderEnabled = enabled
        try? profileRepository.save(profile)

        if enabled {
            await scheduleReminderIfAuthorized()
        } else {
            await notificationManager.cancelDaily()
        }
    }

    /// Request authorization (if needed) and schedule the daily reminder
    /// at the user's current `reminderTime` for the selected weekdays.
    /// Falls back gracefully if the user denies permission.
    private func scheduleReminderIfAuthorized() async {
        guard let profile, let time = profile.reminderTime else { return }
        let status = await notificationManager.authorizationStatus()

        switch status {
        case .notDetermined:
            let granted = await notificationManager.requestAuthorization()
            await refreshAuthStatus()
            if granted {
                await notificationManager.scheduleDaily(
                    time: time,
                    days: profile.reminderDays,
                    sound: profile.reminderSound
                )
            } else {
                profile.reminderEnabled = false
                try? profileRepository.save(profile)
            }
        case .authorized, .provisional, .ephemeral:
            await notificationManager.scheduleDaily(
                time: time,
                days: profile.reminderDays,
                sound: profile.reminderSound
            )
        case .denied:
            profile.reminderEnabled = false
            try? profileRepository.save(profile)
            await refreshAuthStatus()
        @unknown default:
            break
        }
    }

    func setReminderTime(_ date: Date) async {
        guard let profile else { return }
        profile.reminderTime = date
        try? profileRepository.save(profile)
        if profile.reminderEnabled {
            await notificationManager.scheduleDaily(
                time: date,
                days: profile.reminderDays,
                sound: profile.reminderSound
            )
        }
    }

    func setReminderDays(_ days: Set<Weekday>) async {
        guard let profile else { return }
        profile.reminderDays = days
        try? profileRepository.save(profile)
        if profile.reminderEnabled {
            await scheduleReminderIfAuthorized()
        }
    }

    func setReminderSound(_ sound: ReminderSound) async {
        guard let profile else { return }
        profile.reminderSound = sound
        try? profileRepository.save(profile)
        if profile.reminderEnabled {
            await scheduleReminderIfAuthorized()
        }
    }

    // MARK: - Goals

    func setTargetWeight(_ kg: Double) {
        guard let profile else { return }
        profile.targetWeight = kg
        try? profileRepository.save(profile)
    }

    func setStartingWeight(_ kg: Double) {
        guard let profile else { return }
        profile.startingWeight = kg
        try? profileRepository.save(profile)
    }

    func setWeeklyLossGoal(_ kg: Double) {
        guard let profile else { return }
        profile.weeklyLossGoal = kg
        try? profileRepository.save(profile)
    }

    // MARK: - Motivation toggles

    func setMotivationalQuotesEnabled(_ enabled: Bool) {
        guard let profile else { return }
        profile.motivationalQuotesEnabled = enabled
        try? profileRepository.save(profile)
    }

    func setCelebrateStreaksEnabled(_ enabled: Bool) {
        guard let profile else { return }
        profile.celebrateStreaksEnabled = enabled
        try? profileRepository.save(profile)
    }

    func setWeeklyEmailEnabled(_ enabled: Bool) {
        guard let profile else { return }
        profile.weeklyEmailEnabled = enabled
        try? profileRepository.save(profile)
    }

    // MARK: - Formatters

    var notificationPreviewTimeLabel: String {
        guard let profile, let time = profile.reminderTime else { return "20:00" }
        return DateFormatters.hourMinute.string(from: time)
    }

    var notificationPreviewTitle: String {
        String(
            localized: "🌙 今天的体重记录时间到了",
            defaultValue: "🌙 Time to log today's weigh-in"
        )
    }

    var notificationPreviewBody: String {
        String(
            localized: "30 秒记录,长期好习惯",
            defaultValue: "30 seconds today, better habits tomorrow."
        )
    }
}