import Foundation
import SwiftData

/// Versioned schema definition. Add new versions here as the model evolves.
enum WeightFlowSchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] {
        [WeightRecord.self, UserProfile.self]
    }
}

/// Migration plan. Currently empty (single version); populate `stages`
/// when adding new versions to enable automatic migrations.
enum WeightFlowMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [WeightFlowSchemaV1.self]
    }

    static var stages: [MigrationStage] {
        []
    }
}