import SwiftUI

/// Section header with optional right-side action label.
/// Used across Home, Trends, History.
struct SectionTitle: View {
    let title: LocalizedStringKey
    var actionLabel: LocalizedStringKey? = nil
    var onActionTap: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.wfInk)
                .kerning(-0.01 * 17)

            Spacer()

            if let actionLabel {
                Button(action: { onActionTap?() }) {
                    Text(actionLabel)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.wfBlue)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 22)
        .padding(.bottom, 12)
    }
}

#Preview {
    VStack(spacing: 0) {
        SectionTitle(title: "Weight Trend", actionLabel: "30 days")
        SectionTitle(title: "Goal Progress", actionLabel: "Edit")
        SectionTitle(title: "Plain Section Title")
    }
    .padding(.horizontal, 20)
    .background(Color.wfBackground)
}