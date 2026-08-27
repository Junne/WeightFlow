import SwiftUI

/// Header row inside the trend preview card:
/// left = label + average, right = delta + period.
struct TrendHeader: View {
    let averageKg: Double
    let deltaKg: Double          // signed (kg)

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("30 Day Average")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.wfInk3)
                    .textCase(.uppercase)
                    .kerning(0.05 * 12)
                Text("\(formatWeight(averageKg)) kg")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.wfInk)
                    .kerning(-0.02 * 22)
                    .monospacedDigit()
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 1) {
                Text("\(deltaKg >= 0 ? "+" : "")\(formatWeight(deltaKg)) kg")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(deltaColor)
                    .monospacedDigit()
                Text("from start")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.wfInk3)
            }
        }
        .padding(.bottom, 6)
    }

    private var deltaColor: Color {
        deltaKg <= 0 ? Color.wfGreen : Color.wfRed
    }

    private func formatWeight(_ value: Double) -> String {
        String(format: "%.1f", abs(value))
    }
}

#Preview {
    VStack(spacing: 12) {
        TrendHeader(averageKg: 73.1, deltaKg: -1.2)
        TrendHeader(averageKg: 73.1, deltaKg: 0.8)
    }
    .padding()
    .background(Color.wfCard)
}