import SwiftUI

/// Big numerical weight readout (60px number + unit).
/// Internally receives kg and converts to display unit.
struct WeightDisplay: View {
    let weight: Double           // kg
    let unit: WeightUnit

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Current Weight")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.wfInk3)
                .textCase(.uppercase)
                .kerning(0.06 * 13)

            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text(formattedWeight)
                    .font(.system(size: 60, weight: .bold))
                    .foregroundStyle(Color.wfInk)
                    .kerning(-0.04 * 60)
                    .monospacedDigit()
                Text(UnitConversionService.unitLabel(unit))
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(Color.wfInk3)
                    .kerning(-0.01 * 22)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var formattedWeight: String {
        let display = UnitConversionService.toDisplay(weightKg: weight, unit: unit)
        return String(format: "%.1f", display)
    }
}

#Preview {
    WeightDisplay(weight: 72.5, unit: .kg)
        .padding(22)
        .background(Color.wfCard)
}