import SwiftUI

/// Top-of-screen personalized greeting (e.g. "Good morning, Junne").
struct GreetingHeader: View {
    let name: String
    let timeOfDay: GreetingTime
    let subtitle: LocalizedStringKey

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Good \(timeOfDay.label), \(name)")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Color.wfInk)
                .kerning(-0.02 * 28)
            Text(subtitle)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color.wfInk3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 14)
        .padding(.bottom, 18)
    }
}

enum GreetingTime {
    case morning, afternoon, evening

    var label: String {
        switch self {
        case .morning:   return "morning"
        case .afternoon: return "afternoon"
        case .evening:   return "evening"
        }
    }

    /// Derive greeting from current hour.
    static func current(at date: Date = .now, calendar: Calendar = .current) -> GreetingTime {
        let hour = calendar.component(.hour, from: date)
        switch hour {
        case 5..<12:  return .morning
        case 12..<18: return .afternoon
        default:      return .evening
        }
    }
}

#Preview {
    VStack(spacing: 0) {
        GreetingHeader(name: "Junne", timeOfDay: .morning,
                       subtitle: "Keep going, you are making progress")
        GreetingHeader(name: "Junne", timeOfDay: .evening,
                       subtitle: "Time to log today's weigh-in")
    }
    .padding(.horizontal, 20)
    .background(Color.wfBackground)
}