import Foundation

/// Stateless unit conversion helpers. Storage layer always uses kg.
enum UnitConversionService {
    static let kgPerLb: Double = 0.453592

    static func toDisplay(weightKg: Double, unit: WeightUnit) -> Double {
        unit == .lb ? weightKg / kgPerLb : weightKg
    }

    static func toStorage(weight: Double, unit: WeightUnit) -> Double {
        unit == .lb ? weight * kgPerLb : weight
    }

    static func unitLabel(_ unit: WeightUnit) -> String {
        unit == .kg ? "kg" : "lb"
    }
}