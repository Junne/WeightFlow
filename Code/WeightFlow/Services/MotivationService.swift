import Foundation

/// Curated motivational quotes + simple selection logic.
/// Expand the library as the app evolves.
enum MotivationService {
    struct Quote: Identifiable {
        let id = UUID()
        let text: String
        let category: Category

        enum Category {
            case streak, milestone, consistency, encouragement
        }
    }

    static let library: [Quote] = [
        Quote(text: "Consistency beats perfection.",          category: .consistency),
        Quote(text: "Small steps create big changes.",        category: .encouragement),
        Quote(text: "You're building a healthier you.",       category: .encouragement),
        Quote(text: "One weigh-in at a time.",                category: .consistency),
        Quote(text: "Keep the streak alive — you're on it!",  category: .streak),
        Quote(text: "Halfway there — momentum is on.",        category: .milestone),
        Quote(text: "Progress, not perfection.",              category: .consistency)
    ]

    /// Pick a quote appropriate to the current context.
    static func selectQuote(streakDays: Int = 0) -> Quote {
        if streakDays >= 7,
           let streakQuote = library.first(where: { $0.category == .streak }) {
            return streakQuote
        }
        return library.randomElement() ?? library[0]
    }
}