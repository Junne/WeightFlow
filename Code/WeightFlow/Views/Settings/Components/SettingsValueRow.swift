import SwiftUI

/// Settings row with iconified leading cell + label + value + chevron.
/// Tapping the row triggers `action` (typically opens an editor sheet).
struct SettingsValueRow: View {
    let icon: String
    let iconColor: Color
    let label: LocalizedStringKey
    let value: String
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
                Text(value)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color.wfInk3)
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
    VStack(spacing: 0) {
        SettingsValueRow(
            icon: "clock.fill",
            iconColor: Color(red: 1, green: 0.58, blue: 0),
            label: "Reminder Time",
            value: "20:00",
            action: {},
            showDivider: true
        )
        SettingsValueRow(
            icon: "speaker.wave.2.fill",
            iconColor: Color(red: 0.34, green: 0.34, blue: 0.86),
            label: "Sound",
            value: "Chime",
            action: {},
            showDivider: false
        )
    }
    .background(Color.wfBackground)
}