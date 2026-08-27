import Foundation
import SwiftData

/// Singleton user profile. Fetch via repository by a fixed `id`
/// (first-launch provisioning creates a single instance).
@Model
final class UserProfile {
    @Attribute(.unique) var id: UUID
    var name: String?
    var height: Double?               // cm
    var birthDate: Date?
    var genderRaw: String
    var weightUnitRaw: String

    // Goals (all in kg internally)
    var targetWeight: Double?
    var startingWeight: Double?
    var weeklyLossGoal: Double?

    // Reminders
    var reminderEnabled: Bool
    var reminderTime: Date?           // hh:mm only
    var reminderDaysRaw: String       // comma-separated Weekday rawValues
    var reminderSoundRaw: String

    // Motivation
    var motivationalQuotesEnabled: Bool
    var celebrateStreaksEnabled: Bool
    var weeklyEmailEnabled: Bool

    var createdAt: Date

    init(id: UUID = UUID()) {
        self.id = id
        self.genderRaw = Gender.other.rawValue
        self.weightUnitRaw = WeightUnit.kg.rawValue
        self.reminderEnabled = true
        self.reminderDaysRaw = Weekday.allCases
            .map { String($0.rawValue) }
            .joined(separator: ",")
        self.reminderSoundRaw = ReminderSound.chime.rawValue
        self.motivationalQuotesEnabled = true
        self.celebrateStreaksEnabled = true
        self.weeklyEmailEnabled = false
        self.createdAt = .now
    }

    // MARK: - Enum conveniences

    var gender: Gender {
        get { Gender(rawValue: genderRaw) ?? .other }
        set { genderRaw = newValue.rawValue }
    }

    var weightUnit: WeightUnit {
        get { WeightUnit(rawValue: weightUnitRaw) ?? .kg }
        set { weightUnitRaw = newValue.rawValue }
    }

    var reminderDays: Set<Weekday> {
        get {
            let raw = reminderDaysRaw.split(separator: ",").compactMap { Int($0) }
            return Set(raw.compactMap { Weekday(rawValue: $0) })
        }
        set {
            reminderDaysRaw = newValue
                .map { String($0.rawValue) }
                .sorted()
                .joined(separator: ",")
        }
    }

    var reminderSound: ReminderSound {
        get { ReminderSound(rawValue: reminderSoundRaw) ?? .chime }
        set { reminderSoundRaw = newValue.rawValue }
    }
}