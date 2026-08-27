import SwiftUI

/// Frosted-glass preview of how the daily reminder notification will look.
struct NotificationPreviewCard: View {
    let timeLabel: String
    let title: String
    let bodyText: String

    var body: some View {
        VStack(spacing: 8) {
            Text("NOTIFICATION PREVIEW · \(timeLabel)")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color.wfInk3)
                .tracking(0.02 * 12)
                .frame(maxWidth: .infinity)

            HStack(alignment: .top, spacing: 10) {
                appIcon

                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text("WeightFlow")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.wfInk2)
                        Spacer()
                        Text("now")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color.wfInk3)
                    }

                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.wfInk)

                    Text(bodyText)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.wfInk2)
                        .lineSpacing(1.5)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.18), radius: 8, x: 0, y: 2)
        }
        .padding(.horizontal, 8)
        .padding(.top, 24)
        .padding(.bottom, 4)
    }

    private var appIcon: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(LinearGradient(
                    colors: [Color.wfGreen, Color.wfGreenDeep],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: 40, height: 40)
                .shadow(color: Color.wfGreen.opacity(0.3), radius: 2)
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white)
        }
    }
}

#Preview {
    NotificationPreviewCard(
        timeLabel: "20:00",
        title: "🌙 今天的体重记录时间到了",
        bodyText: "30 秒记录,长期好习惯"
    )
    .background(Color.wfBackground)
}