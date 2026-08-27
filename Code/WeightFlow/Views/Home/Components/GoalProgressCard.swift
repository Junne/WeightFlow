import SwiftUI

/// Goal Progress card. New design (vs. old `Lose to 70 kg / 2.5 kg to go`):
/// - Title moves to the **top of the card**, bold, right-aligned
/// - Body: ProgressRing on the left, Current / Goal / Remaining label-value
///   rows on the right (Goal highlighted in green)
struct GoalProgressCard: View {
    let progressPercent: Double      // 0...1
    let current: Double              // kg
    let target: Double               // kg
    let unit: WeightUnit

    private var remaining: Double { max(0, current - target) }

    var body: some View {
        CardSurface(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Spacer()
                    Text("Goal Progress")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.wfInk)
                }

                HStack(alignment: .center, spacing: 22) {
                    ProgressRing(
                        percent: progressPercent,
                        centerTitle: "\(Int((progressPercent * 100).rounded()))%",
                        centerSubtitle: "complete"
                    )

                    VStack(alignment: .leading, spacing: 10) {
                        row(label: "Current", value: format(current), emphasis: false)
                        row(label: "Goal",    value: format(target),  emphasis: true)
                        Rectangle()
                            .fill(Color.wfLine)
                            .frame(height: 0.5)
                        row(label: "Remaining", value: format(remaining), emphasis: false)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    // MARK: - Helpers

    private func row(label: LocalizedStringKey, value: String, emphasis: Bool) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(Color.wfInk3)
            Spacer()
            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(emphasis ? Color.wfGreenDeep : Color.wfInk)
                .monospacedDigit()
        }
    }

    private func format(_ kg: Double) -> String {
        let display = UnitConversionService.toDisplay(weightKg: kg, unit: unit)
        return "\(String(format: "%.1f", display)) \(UnitConversionService.unitLabel(unit))"
    }
}

#Preview {
    VStack(spacing: 16) {
        GoalProgressCard(
            progressPercent: 0.75,
            current: 72.5,
            target: 70,
            unit: .kg
        )
        GoalProgressCard(
            progressPercent: 0.30,
            current: 76.0,
            target: 70,
            unit: .kg
        )
    }
    .padding(20)
    .background(Color.wfBackground)
}