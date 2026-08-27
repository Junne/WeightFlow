import SwiftUI

/// Square stats card with iconified chip + big number + label + subtitle.
/// Used in the Trends 2×2 statistics grid.
struct StatsCard: View {
    enum Style {
        case green, blue, orange, purple, red

        var iconBg: Color {
            switch self {
            case .green:  return Color.wfGreenSoft
            case .blue:   return Color.wfBlue.opacity(0.10)
            case .orange: return Color.wfOrangeSoft
            case .purple: return Color(red: 0.69, green: 0.32, blue: 0.87).opacity(0.12)
            case .red:    return Color.wfRedSoft
            }
        }
        var iconFg: Color {
            switch self {
            case .green:  return Color.wfGreenDeep
            case .blue:   return Color.wfBlue
            case .orange: return Color.wfOrange
            case .purple: return Color(red: 0.50, green: 0.20, blue: 0.80)
            case .red:    return Color.wfRed
            }
        }
        /// Tint applied to the value text (matches the icon foreground).
        var valueColor: Color {
            switch self {
            case .green:  return Color.wfGreenDeep
            case .blue:   return Color.wfBlue
            case .orange: return Color.wfOrange
            case .purple: return Color(red: 0.50, green: 0.20, blue: 0.80)
            case .red:    return Color.wfRed
            }
        }
    }

    let icon: String
    let value: String
    var unit: String? = nil
    let label: LocalizedStringKey
    var subtitle: LocalizedStringKey? = nil
    let style: Style

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(style.iconBg)
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(style.iconFg)
            }

            (
                Text(value)
                    .foregroundStyle(style.valueColor)
                    .font(.system(size: 19, weight: .bold)) +
                Text(unit.map { " \($0)" } ?? "")
                    .foregroundStyle(Color.wfInk3)
                    .font(.system(size: 11, weight: .medium))
            )
            .kerning(-0.02 * 19)
            .monospacedDigit()

            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Color.wfInk)
                .lineLimit(1)

            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.wfInk3)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.wfCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    VStack(spacing: 12) {
        HStack(spacing: 10) {
            StatsCard(icon: "chart.line.uptrend.xyaxis",
                      value: "-0.02", unit: "kg",
                      label: "Weekly avg change", subtitle: "Per week on average",
                      style: .purple)
            StatsCard(icon: "checkmark.circle",
                      value: "85", unit: "%",
                      label: "Consistency", subtitle: "Days logged this month",
                      style: .orange)
        }
        HStack(spacing: 10) {
            StatsCard(icon: "flame.fill",
                      value: "30", unit: "d",
                      label: "Best streak", subtitle: "Consecutive days logged",
                      style: .red)
        }
    }
    .padding(16)
    .background(Color.wfBackground)
}