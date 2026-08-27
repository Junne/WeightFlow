import SwiftUI
import Charts

/// A reusable smooth line + area chart for time-series data.
///
/// **Independent component** — depends only on `ChartPoint` (date, weight)
/// and standard SwiftUI/Charts APIs. No project-specific types.
///
/// - Parameters:
///   - points: ordered data points (either direction is fine)
///   - height: chart frame height (default 180)
///   - lineColor: stroke + dot color (default: system green)
struct TrendChart: View {
    let points: [ChartPoint]
    var height: CGFloat = 180
    var lineColor: Color = .green

    var body: some View {
        if points.isEmpty {
            emptyState
        } else {
            chartContent
        }
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 32))
                .foregroundStyle(.secondary)
            Text("No data in this range")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
    }

    // MARK: - Chart

    private var chartContent: some View {
        Chart {
            // 1) Gradient area under the line
            ForEach(points) { point in
                AreaMark(
                    x: .value("Date", point.date),
                    y: .value("Weight", point.weight)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(areaGradient)
            }

            // 2) Smooth line
            ForEach(points) { point in
                LineMark(
                    x: .value("Date", point.date),
                    y: .value("Weight", point.weight)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(lineColor)
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
            }
        }
        .chartXAxis(.hidden)
        .chartYAxis {
            // 4 evenly-distributed weight labels on the leading edge.
            AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { _ in
                AxisGridLine()
                    .foregroundStyle(Color.wfLine.opacity(0.5))
                AxisValueLabel()
                    .foregroundStyle(Color.wfInk3)
                    .font(.system(size: 11, weight: .medium))
            }
        }
        .chartPlotStyle { plot in
            plot.background(.clear)
        }
        .chartYScale(domain: yDomain)
        .frame(height: height)
    }

    // MARK: - Computed

    private var yDomain: ClosedRange<Double> {
        let weights = points.map(\.weight)
        guard let minW = weights.min(), let maxW = weights.max() else { return 0...1 }
        let range = maxW - minW
        let padding = max(0.5, range * 0.2)
        return (minW - padding)...(maxW + padding)
    }

    // MARK: - Styles

    private var areaGradient: LinearGradient {
        LinearGradient(
            colors: [lineColor.opacity(0.22), lineColor.opacity(0)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

#Preview {
    let now = Date()
    let cal = Calendar.current
    let values: [Double] = [
        74.3, 74.0, 74.4, 73.8, 73.7, 74.1, 73.5, 73.8, 73.3, 73.6,
        73.2, 73.4, 72.9, 73.1, 72.8, 73.0, 72.6, 72.8, 72.5, 72.7,
        72.4, 72.6, 72.3, 72.5, 72.2, 72.4, 72.1, 72.3, 72.0, 72.5
    ]
    let points = values.enumerated().map { idx, kg in
        ChartPoint(
            date: cal.date(byAdding: .day, value: -(values.count - 1 - idx), to: now)!,
            weight: kg
        )
    }
    return TrendChart(points: points, lineColor: .green)
        .padding()
        .background(Color.white)
}