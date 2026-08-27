import SwiftUI
import SwiftData

@main
struct WeightFlowApp: App {
    let container: ModelContainer = {
        do {
            // SwiftData/CoreData expects Library/Application Support/ to exist
            // before it can open the default store. iOS does not pre-create it,
            // and a missing directory logs `errno 2` and prevents the first
            // launch from succeeding on some devices.
            let appSupport = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            let storeURL = appSupport.appendingPathComponent("WeightFlow.store")
            let configuration = ModelConfiguration(url: storeURL)
            return try ModelContainer(
                for: Schema(versionedSchema: WeightFlowSchemaV1.self),
                migrationPlan: WeightFlowMigrationPlan.self,
                configurations: configuration
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(container)
    }
}