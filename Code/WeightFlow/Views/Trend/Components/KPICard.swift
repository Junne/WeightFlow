import SwiftUI

/// Three-up KPI card used in the Trends page header row.
///
/// New design (vs. the previous top-accent-bar variant):
/// - Icon in a colored rounded-square (top-left) instead of an accent strip
/// - Uppercase `label` + big `value` + descriptive `subtitle` below
struct KPICard: View {
    let iconName: String
    let iconBg: Color
    let iconFg: Color
    let label: LocalizedStringKey
    let value: String
    let unit: String?
    let subtitle: LocalizedStringKey

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: iconName)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(iconFg)
                    .frame(width: 22, height: 22)
                    .background(iconBg)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                Text(label)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.wfInk3)
                    .textCase(.uppercase)
                    .kerning(0.04 * 11)
            }

            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.wfInk)
                    .kerning(-0.02 * 22)
                    .monospacedDigit()
                if let unit {
                    Text(unit)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.wfInk3)
                }
            }

            Text(subtitle)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color.wfInk3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.wfCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    HStack(spacing: 10) {
        KPICard(iconName: "person.fill",
                iconBg: Color.wfGreenSoft, iconFg: Color.wfGreenDeep,
                label: "CURRENT", value: "72.5", unit: "kg", subtitle: "Today")
        KPICard(iconName: "arrow.up.arrow.down",
                iconBg: Color.wfBlue.opacity(0.10), iconFg: Color.wfBlue,
                label: "CHANGE", value: "-0.1", unit: "kg", subtitle: "Lost")
        KPICard(iconName: "arrow.down.to.line",
                iconBg: Color.wfOrangeSoft, iconFg: Color.wfOrange,
                label: "LOWEST", value: "71.4", unit: "kg", subtitle: "All time")
    }
    .padding(16)
    .background(Color.wfBackground)
}