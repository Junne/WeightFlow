import SwiftUI

/// Footer card summarizing the selected month's logging stats.
struct MonthSummaryCard: View {
    let summary: MonthSummary
    let weightUnit: WeightUnit

    var body: some View {
        HStack(spacing: 16) {
            iconBadge

            VStack(alignment: .leading, spacing: 2) {
                Text("\(summary.monthLabel) · \(summary.loggedDays) / \(summary.totalDays) logged")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.wfInk3)

                HStack(spacing: 4) {
                    Text("Average")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color.wfInk2)
                    Text(formatted(summary.averageKg))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.wfGreenDeep)
                        .monospacedDigit()
                    Text("·")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(Color.wfInk3)
                    Text(formattedSigned(summary.monthOverMonthKg))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.wfGreenDeep)
                        .monospacedDigit()
                    Text("month over month")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color.wfInk2)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.wfCard)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 2, x: 0, y: 1)
    }

    private var iconBadge: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.wfGreenSoft)
                .frame(width: 40, height: 40)
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.wfGreenDeep)
        }
    }

    private func formatted(_ kg: Double) -> String {
        let display = UnitConversionService.toDisplay(weightKg: kg, unit: weightUnit)
        return "\(String(format: "%.1f", display)) kg"
    }

    private func formattedSigned(_ kg: Double) -> String {
        let abs = UnitConversionService.toDisplay(weightKg: Swift.abs(kg), unit: weightUnit)
        let sign = kg >= 0 ? "+" : "-"
        return "\(sign)\(String(format: "%.1f", abs)) kg"
    }
}

#Preview {
    MonthSummaryCard(
        summary: MonthSummary(
            monthLabel: "July 2026",
            loggedDays: 24,
            totalDays: 31,
            averageKg: 72.9,
            monthOverMonthKg: -1.2
        ),
        weightUnit: .kg
    )
    .padding()
    .background(Color.wfBackground)
}