import SwiftUI

/// "This week / Daily log rate" stat card.
///
/// Renders 7 vertical bars for Mon → Sun of the current calendar week.
/// Logged days get a tall purple bar; missed days get a short muted bar.
struct WeeklyLogRateCard: View {
    /// Indices: 0 = Monday, 6 = Sunday.
    let weekDays: [Bool]
    private let labels = ["M", "T", "W", "T", "F", "S", "S"]

    /// Day-of-week for "today" (0 = Monday, 6 = Sunday) — used to highlight
    /// the current day in the bar visualization.
    private var todayIndex: Int {
        let weekday = Calendar.current.component(.weekday, from: .now) // 1 = Sunday
        return weekday == 1 ? 6 : weekday - 2
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("This week")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.wfInk)
                Text("Daily log rate")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.wfInk3)
            }

            HStack(alignment: .bottom, spacing: 8) {
                ForEach(0..<7, id: \.self) { i in
                    VStack(spacing: 6) {
                        bar(for: i)
                        Text(labels[i])
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(i == todayIndex ? Color.wfInk : Color.wfInk3)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 56)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.wfCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 2, x: 0, y: 1)
    }

    // MARK: - Subviews

    @ViewBuilder
    private func bar(for index: Int) -> some View {
        let logged = index < weekDays.count && weekDays[index]
        let isToday = index == todayIndex
        RoundedRectangle(cornerRadius: 3, style: .continuous)
            .fill(logged ? Color.wfBlue : Color.wfBackground)
            .frame(height: logged ? 38 : 16)
            .overlay {
                if !logged {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .strokeBorder(Color.wfLine, lineWidth: 0.5)
                }
            }
            .opacity(isToday ? 1.0 : 0.95)
    }
}

#Preview {
    WeeklyLogRateCard(weekDays: [true, true, true, false, false, false, false])
        .frame(width: 200)
        .padding()
        .background(Color.wfBackground)
}