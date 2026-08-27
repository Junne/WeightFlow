import Foundation

/// BMI computation. Stateless.
enum BMIService {
    static func bmi(weightKg: Double, heightCm: Double) -> Double {
        let heightM = heightCm / 100
        guard heightM > 0 else { return 0 }
        return weightKg / (heightM * heightM)
    }

    static func category(_ bmi: Double) -> String {
        switch bmi {
        case ..<18.5:    return "Underweight"
        case 18.5..<25:  return "Normal"
        case 25..<30:    return "Overweight"
        default:         return "Obese"
        }
    }
}