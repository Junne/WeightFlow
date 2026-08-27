import SwiftUI

/// Settings row with iconified leading cell + label + M/T/W/T/F/S/S day chips
/// showing current repeat selection + chevron.
struct SettingsFrequencyRow: View {
    let icon: String
    let iconColor: Color
    let label: LocalizedStringKey
    let selectedDays: Set<Weekday>
    let action: () -> Void
    let showDivider: Bool

    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 12) {
                iconBadge
                Text(label)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color.wfInk)
                Spacer()
                HStack(spacing: 4) {
                    ForEach(Weekday.allCases) { day in
                        dayChip(for: day)
                    }
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.wfInk4)
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(Color.wfCard)
        .overlay(alignment: .bottom) {
            if showDivider {
                Rectangle()
                    .fill(Color.wfLine)
                    .frame(height: 0.5)
                    .padding(.leading, 60)
            }
        }
    }

    private func dayChip(for day: Weekday) -> some View {
        let isOn = selectedDays.contains(day)
        return Text(day.shortLabel)
            .font(.system(size: 14, weight: isOn ? .semibold : .medium))
            .foregroundStyle(isOn ? Color.white : Color.wfInk3)
            .frame(width: 22, height: 22)
            .background(isOn ? Color.wfGreen : Color.wfBackground)
            .clipShape(Circle())
    }

    private var iconBadge: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(iconColor)
                .frame(width: 28, height: 28)
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
        }
    }
}

#Preview {
    SettingsFrequencyRow(
        icon: "calendar",
        iconColor: Color(red: 1, green: 0.8, blue: 0),
        label: "Repeat",
        selectedDays: Set(Weekday.allCases),
        action: {},
        showDivider: false
    )
    .background(Color.wfBackground)
}