import Foundation
import SwiftData

/// CRUD operations on the singleton `UserProfile`.
/// `UserProfile` is treated as a single-instance model — fetched (or created
/// on first launch) by a fixed UUID, then updated in place.
@MainActor
final class UserProfileRepository {

    /// Stable identifier for the singleton profile (kept across launches).
    static let singletonId = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    /// Fetch the singleton profile, creating one with defaults on first access.
    func fetchOrCreate() throws -> UserProfile {
        let targetId = Self.singletonId
        let descriptor = FetchDescriptor<UserProfile>(
            predicate: #Predicate { $0.id == targetId }
        )
        if let existing = try context.fetch(descriptor).first {
            return existing
        }

        let profile = UserProfile(id: Self.singletonId)
        context.insert(profile)
        try context.save()
        return profile
    }

    /// Persist pending changes to the singleton profile.
    func save(_ profile: UserProfile) throws {
        try context.save()
    }

    /// Mutate and persist in one step.
    func update(_ profile: UserProfile, mutate: (UserProfile) -> Void) throws {
        mutate(profile)
        try context.save()
    }
}