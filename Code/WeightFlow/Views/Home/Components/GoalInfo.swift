import SwiftUI

/// Right side of the Goal Progress card:
/// goal title, status subtitle, current→target numeric display.
struct GoalInfo: View {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let current: Double
    let target: Double
    let unit: WeightUnit

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.wfInk)
                .kerning(-0.01 * 16)

            Text(subtitle)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.wfInk3)
                .padding(.top, 2)

            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text(format(current))
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.wfInk)
                    .kerning(-0.02 * 22)
                    .monospacedDigit()

                Image(systemName: "arrow.right")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(Color.wfInk4)

                Text(format(target))
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.wfInk3)
                    .monospacedDigit()

                Text(UnitConversionService.unitLabel(unit))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.wfInk3)
            }
            .padding(.top, 10)
        }
    }

    private func format(_ value: Double) -> String {
        let display = UnitConversionService.toDisplay(weightKg: value, unit: unit)
        return String(format: "%.1f", display)
    }
}

#Preview {
    GoalInfo(
        title: "Lose to 70 kg",
        subtitle: "2.5 kg to go · on track",
        current: 72.5,
        target: 70,
        unit: .kg
    )
    .padding()
    .background(Color.wfCard)
}