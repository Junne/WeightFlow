import Foundation

// MARK: - Display & Storage

enum WeightUnit: String, CaseIterable, Codable {
    case kg, lb
}

enum Gender: String, CaseIterable, Codable {
    case male, female, other
}

enum RecordSource: String, CaseIterable, Codable {
    case manual, healthkit
}

// MARK: - Quick Tags (during recording)

enum QuickTag: String, CaseIterable, Codable, Identifiable {
    case morning, afterMeal, workout, hydrated, sleepy

    var id: String { rawValue }

    var label: String {
        switch self {
        case .morning:    return String(localized: "Morning", defaultValue: "Morning")
        case .afterMeal:  return String(localized: "After Meal", defaultValue: "After Meal")
        case .workout:    return String(localized: "Workout", defaultValue: "Workout")
        case .hydrated:   return String(localized: "Hydrated", defaultValue: "Hydrated")
        case .sleepy:     return String(localized: "Sleepy", defaultValue: "Sleepy")
        }
    }

    var iconName: String {
        switch self {
        case .morning:    return "sun.max.fill"
        case .afterMeal:  return "fork.knife"
        case .workout:    return "heart.fill"
        case .hydrated:   return "drop.fill"
        case .sleepy:     return "moon.fill"
        }
    }
}

// MARK: - Trend / Analytics

enum TrendRange: String, CaseIterable, Codable {
    case week, month, quarter, year

    var days: Int {
        switch self {
        case .week: return 7
        case .month: return 30
        case .quarter: return 90
        case .year: return 365
        }
    }

    var label: String {
        switch self {
        case .week: return "7D"
        case .month: return "30D"
        case .quarter: return "90D"
        case .year: return "1Y"
        }
    }
}

// MARK: - History

enum HistoryFilter: String, CaseIterable, Identifiable {
    case all, withNotes, downDays, thisWeek

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all:        return String(localized: "All Records", defaultValue: "All Records")
        case .withNotes:  return String(localized: "With Notes", defaultValue: "With Notes")
        case .downDays:   return String(localized: "Down Days", defaultValue: "Down Days")
        case .thisWeek:   return String(localized: "This Week", defaultValue: "This Week")
        }
    }
}

/// Sort order for the History records list. Picked from the filter sheet.
enum HistorySort: String, CaseIterable, Identifiable {
    case newestFirst, oldestFirst, biggestChange

    var id: String { rawValue }

    var label: String {
        switch self {
        case .newestFirst:   return String(localized: "Newest first", defaultValue: "Newest first")
        case .oldestFirst:   return String(localized: "Oldest first", defaultValue: "Oldest first")
        case .biggestChange: return String(localized: "Biggest change", defaultValue: "Biggest change")
        }
    }
}

// MARK: - Settings

enum ReminderSound: String, CaseIterable, Codable, Identifiable {
    case chime, bell, soft, silent

    var id: String { rawValue }

    var label: String {
        switch self {
        case .chime:  return String(localized: "Chime", defaultValue: "Chime")
        case .bell:   return String(localized: "Bell", defaultValue: "Bell")
        case .soft:   return String(localized: "Soft", defaultValue: "Soft")
        case .silent: return String(localized: "Silent", defaultValue: "Silent")
        }
    }
}

enum Weekday: Int, CaseIterable, Codable, Identifiable {
    case monday = 1, tuesday = 2, wednesday = 3, thursday = 4
    case friday = 5, saturday = 6, sunday = 7

    var id: Int { rawValue }

    var shortLabel: String {
        switch self {
        case .monday:    return "M"
        case .tuesday:   return "T"
        case .wednesday: return "W"
        case .thursday:  return "T"
        case .friday:    return "F"
        case .saturday:  return "S"
        case .sunday:    return "S"
        }
    }
}

// MARK: - Achievements

enum Achievement: String, Codable {
    case streak7, streak15, streak30, streak50
    case goal25, goal50, goal75, goal100
    case firstRecord, comebackAfterBreak
}