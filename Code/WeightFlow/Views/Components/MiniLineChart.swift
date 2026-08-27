import SwiftUI
import Charts

/// A single data point on a weight chart.
struct ChartPoint: Identifiable, Hashable {
    let id = UUID()
    let date: Date
    let weight: Double          // kg
}

/// Compact smooth line + area chart used on the Home dashboard.
/// Trends page reuses this with a larger height.
struct MiniLineChart: View {
    let points: [ChartPoint]
    var height: CGFloat = 130

    var body: some View {
        Chart {
            ForEach(points) { point in
                AreaMark(
                    x: .value("Date", point.date),
                    y: .value("Weight", point.weight)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.wfGreen.opacity(0.25), Color.wfGreen.opacity(0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }

            ForEach(points) { point in
                LineMark(
                    x: .value("Date", point.date),
                    y: .value("Weight", point.weight)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(Color.wfGreen)
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
            }

            if let last = points.last {
                PointMark(
                    x: .value("Date", last.date),
                    y: .value("Weight", last.weight)
                )
                .foregroundStyle(Color.wfGreen)
                .symbolSize(60)
                .symbol {
                    Circle()
                        .fill(.white)
                        .overlay(Circle().stroke(Color.wfGreen, lineWidth: 2.5))
                        .frame(width: 9, height: 9)
                }
            }
        }
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .frame(height: height)
    }
}

#Preview {
    let now = Date()
    let calendar = Calendar.current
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
    return MiniLineChart(points: points)
        .padding()
        .background(Color.white)
}