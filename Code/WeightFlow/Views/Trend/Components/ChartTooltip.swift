import SwiftUI

/// Dark tooltip pinned above a chart data point.
/// Used by `TrendChart` and reusable elsewhere.
struct ChartTooltip: View {
    let date: Date
    let weight: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(dateLabel)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.6))
            Text("\(formattedWeight) kg")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.white)
                .monospacedDigit()
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .background(Color.black)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .shadow(color: .black.opacity(0.25), radius: 16, x: 0, y: 6)
    }

    private var dateLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }

    private var formattedWeight: String {
        String(format: "%.1f", weight)
    }
}

#Preview {
    ChartTooltip(date: Date(), weight: 72.5)
        .padding()
        .background(Color.gray)
}