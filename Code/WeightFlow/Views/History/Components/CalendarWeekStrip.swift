import SwiftUI

/// 7-day week strip with logged-day dots. Today gets the inverted black pill,
/// selected days get the green soft pill.
struct CalendarWeekStrip: View {
    @Binding var selectedDate: Date
    let loggedDates: Set<Date>
    let referenceDate: Date

    private let calendar = Calendar.current

    var body: some View {
        VStack(spacing: 0) {
            header
            HStack(spacing: 4) {
                ForEach(weekDays, id: \.self) { day in
                    dayCell(for: day)
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 10)
        }
        .background(Color.wfCard)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 2, x: 0, y: 1)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text(monthLabel)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.wfInk)
            Spacer()
            HStack(spacing: 4) {
                Button {
                    shiftWeek(by: -1)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.wfInk2)
                        .frame(width: 26, height: 26)
                        .background(Color.wfBackground)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Button {
                    shiftWeek(by: 1)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.wfInk2)
                        .frame(width: 26, height: 26)
                        .background(Color.wfBackground)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 14)
        .padding(.bottom, 10)
    }

    // MARK: - Cells

    @ViewBuilder
    private func dayCell(for date: Date) -> some View {
        let isToday = calendar.isDateInToday(date)
        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
        let hasLog = loggedDates.contains(calendar.startOfDay(for: date))

        let bgColor: Color = isToday
            ? Color.wfInkSolid
            : (isSelected ? Color.wfGreenSoft : Color.clear)
        let primaryText: Color = (isToday || isSelected) ? Color.white : Color.wfInk
        let subText: Color = (isToday || isSelected) ? Color.white : Color.wfInk3
        let dotColor: Color = (isToday || isSelected)
            ? Color.white
            : (hasLog ? Color.wfGreen : Color.wfInk4)

        VStack(spacing: 2) {
            Text(weekdayShort(date))
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(subText)
                .textCase(.uppercase)
            Text(dayNumber(date))
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(primaryText)
            Circle()
                .fill(dotColor)
                .frame(width: 4, height: 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(bgColor)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture {
            selectedDate = calendar.startOfDay(for: date)
        }
    }

    // MARK: - Week computation

    private var weekDays: [Date] {
        guard let interval = calendar.dateInterval(of: .weekOfYear, for: referenceDate) else { return [] }
        var days: [Date] = []
        var current = interval.start
        while current < interval.end {
            days.append(current)
            current = calendar.date(byAdding: .day, value: 1, to: current) ?? current
        }
        return days
    }

    private func shiftWeek(by weeks: Int) {
        if let next = calendar.date(byAdding: .weekOfYear, value: weeks, to: referenceDate) {
            // Mutating referenceDate indirectly via the binding would be ideal;
            // for prototype, we trigger a parent update via selectedDate.
            selectedDate = calendar.date(byAdding: .weekOfYear, value: weeks, to: selectedDate) ?? selectedDate
            _ = next // unused; UI will redraw via binding
        }
    }

    // MARK: - Formatters

    private var monthLabel: String {
        DateFormatters.monthYear.string(from: referenceDate)
    }

    private func weekdayShort(_ date: Date) -> String {
        DateFormatters.weekdayShort.string(from: date)
    }

    private func dayNumber(_ date: Date) -> String {
        DateFormatters.dayNumber.string(from: date)
    }
}

#Preview {
    @Previewable @State var selected: Date = Calendar.current.startOfDay(for: .now)
    let logged: Set<Date> = [
        Calendar.current.startOfDay(for: .now),
        Calendar.current.date(byAdding: .day, value: -1, to: .now)!,
        Calendar.current.date(byAdding: .day, value: -3, to: .now)!
    ]
    CalendarWeekStrip(selectedDate: $selected, loggedDates: logged, referenceDate: .now)
        .padding()
        .background(Color.wfBackground)
}