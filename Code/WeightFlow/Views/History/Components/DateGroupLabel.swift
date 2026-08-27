import SwiftUI

/// Day header above a date group: month + day on the left, daily average on the right.
struct DateGroupLabel: View {
    let date: Date
    let isToday: Bool
    let averageKg: Double?
    let weightUnit: WeightUnit

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 0) {
                Text(dayNumberText)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.wfInk)
                    .kerning(-0.01 * 18)
                Text(weekdayText)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.wfInk3)
            }

            Spacer()

            if let averageKg {
                HStack(spacing: 4) {
                    Text("Avg")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.wfInk3)
                    Text("\(formattedWeight(averageKg))")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.wfInk2)
                        .monospacedDigit()
                }
            }
        }
        .padding(.horizontal, 6)
        .padding(.bottom, 8)
    }

    private var dayNumberText: String {
        DateFormatters.monthDay.string(from: date)
    }

    private var weekdayText: String {
        let name = DateFormatters.weekdayFull.string(from: date)
        return isToday ? "\(name) · Today" : name
    }

    private func formattedWeight(_ kg: Double) -> String {
        let display = UnitConversionService.toDisplay(weightKg: kg, unit: weightUnit)
        return "\(String(format: "%.1f", display)) kg"
    }
}

#Preview {
    VStack(spacing: 16) {
        DateGroupLabel(date: .now, isToday: true, averageKg: 72.5, weightUnit: .kg)
        DateGroupLabel(date: Calendar.current.date(byAdding: .day, value: -1, to: .now)!,
                       isToday: false, averageKg: 72.8, weightUnit: .kg)
        DateGroupLabel(date: Calendar.current.date(byAdding: .day, value: -2, to: .now)!,
                       isToday: false, averageKg: nil, weightUnit: .kg)
    }
    .padding()
    .background(Color.wfBackground)
}