import SwiftUI

/// Settings row with iconified leading cell + label + iOS-style toggle.
struct SettingsToggleRow: View {
    let icon: String
    let iconColor: Color
    let label: LocalizedStringKey
    @Binding var isOn: Bool
    let showDivider: Bool

    var body: some View {
        HStack(spacing: 12) {
            iconBadge
            Text(label)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(Color.wfInk)
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(Color.wfGreen)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 44)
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
    @Previewable @State var on = true
    VStack(spacing: 0) {
        SettingsToggleRow(
            icon: "bell.fill",
            iconColor: Color(red: 1, green: 0.27, blue: 0.23),
            label: "Daily Weight Reminder",
            isOn: $on,
            showDivider: true
        )
        SettingsToggleRow(
            icon: "star.fill",
            iconColor: Color(red: 1, green: 0.58, blue: 0),
            label: "Motivational Quotes",
            isOn: $on,
            showDivider: false
        )
    }
    .background(Color.wfBackground)
}