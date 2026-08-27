import Foundation

/// Cached `DateFormatter` instances.
///
/// `DateFormatter` is expensive to construct (tens of microseconds to a few ms,
/// plus thread-safety setup) and was previously re-created on every view
/// rendering across 8+ sites. Cache each format once at module load.
enum DateFormatters {

    /// `20:00` — 24-hour HH:mm, used for reminder-time labels.
    static let hourMinute: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f
    }()

    /// `July 2026` — full month + year.
    static let monthYear: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f
    }()

    /// `July` — full month, no year.
    static let month: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMMM"
        return f
    }()

    /// `Jul 5` — short month + day.
    static let shortMonthDay: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f
    }()

    /// `July 5` — full month + day.
    static let monthDay: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMMM d"
        return f
    }()

    /// `Monday` — full weekday name.
    static let weekdayFull: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEEE"
        return f
    }()

    /// `Mon` — short weekday name.
    static let weekdayShort: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f
    }()

    /// `5` — day-of-month number only.
    static let dayNumber: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "d"
        return f
    }()
}