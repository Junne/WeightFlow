import SwiftUI

/// "30-Day Trend" mini card shown on the home dashboard.
/// Self-titled: header (title + date range subtitle + delta pill) is owned by
/// this card now — no need for an external `SectionTitle` wrapper.
struct TrendPreviewCard: View {
    let points: [ChartPoint]
    let dateLabels: [String]

    /// Signed kg change across the rendered window (oldest → newest).
    var deltaKg: Double? {
        guard let first = points.first?.weight,
              let last = points.last?.weight,
              first != last else { return nil }
        return last - first
    }

    var body: some View {
        CardSurface(padding: 18) {
            VStack(alignment: .leading, spacing: 0) {
                header
                MiniLineChart(points: points)
                if !dateLabels.isEmpty {
                    ChartAxisLabels(labels: dateLabels)
                }
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text("30-Day Trend")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color.wfInk)
                if let range = dateRangeLabel {
                    Text(range)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.wfInk3)
                }
            }

            Spacer()

            if let delta = deltaKg, let pill = formatDeltaPill(delta) {
                Text(pill)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(delta < 0 ? Color.wfGreenDeep : Color.wfRed)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(delta < 0 ? Color.wfGreenSoft : Color.wfRedSoft)
                    .clipShape(Capsule())
            }
        }
        .padding(.bottom, 14)
    }

    // MARK: - Helpers

    /// "Jun 26 – Jul 26" — from oldest to newest point's date, formatted with
    /// the shared shortMonthDay formatter (so it respects system locale).
    private var dateRangeLabel: String? {
        guard let first = points.first?.date,
              let last = points.last?.date else { return nil }
        let f = DateFormatters.shortMonthDay
        return "\(f.string(from: first)) – \(f.string(from: last))"
    }

    /// Returns the pill text for the window delta, e.g. "−2.3 kg" / "+0.5 kg".
    private func formatDeltaPill(_ delta: Double) -> String? {
        guard abs(delta) > 0.05 else { return nil }
        let sign = delta > 0 ? "+" : "−"
        let value = String(format: "%.1f", abs(delta))
        return "\(sign)\(value) kg"
    }
}

#Preview {
    let calendar = Calendar.current
    let now = Date()
    let values: [Double] = [
        74.3, 74.0, 74.4, 73.8, 73.7, 74.1, 73.5, 73.8, 73.3, 73.6,
        73.2, 73.4, 72.9, 73.1, 72.8, 73.0, 72.6, 72.8, 72.5, 72.7,
        72.4, 72.6, 72.3, 72.5, 72.2, 72.4, 72.1, 72.3, 72.0, 72.5
    ]
    let points = values.enumerated().map { idx, kg in
        ChartPoint(
            date: calendar.date(byAdding: .day, value: -(values.count - 1 - idx), to: now)!,
            weight: kg
        )
    }
    return TrendPreviewCard(
        points: points,
        dateLabels: ["Jun 26", "Jul 4", "Jul 12", "Jul 20"]
    )
    .padding()
    .background(Color.wfBackground)
}