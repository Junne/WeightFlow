import SwiftUI

/// Slim top app bar on Home: brand logo + name + bell (decorative) + avatar.
///
/// Replaces the previous `GreetingHeader` ("Good morning, name") — the design
/// shifted from a personal greeting to a product chrome bar.
///
/// The bell is intentionally non-interactive and **has no red dot**: the app
/// has no real notifications surface yet, so an unread badge would be
/// misleading. Add the badge back once a notifications feed lands.
struct HomeAppBar: View {
    let userInitial: String

    var body: some View {
        HStack(spacing: 10) {
            logoBadge

            Text("WeightFlow")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.wfInk)

            Spacer()

            bellIcon

            avatarCircle
        }
        .frame(height: 44)
    }

    // MARK: - Subviews

    private var logoBadge: some View {
        Image(systemName: "drop.fill")
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 28, height: 28)
            .background(
                LinearGradient(
                    colors: [Color.wfGreen, Color.wfGreenDeep],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var bellIcon: some View {
        Image(systemName: "bell.fill")
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Color.wfInk)
            .frame(width: 28, height: 28)
            .background(Color.wfCard)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color.wfLine, lineWidth: 1)
            )
    }

    private var avatarCircle: some View {
        Text(userInitial)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Color.wfGreenDeep)
            .frame(width: 32, height: 32)
            .background(Color.wfGreenSoft)
            .clipShape(Circle())
            .overlay(Circle().stroke(Color.wfLine, lineWidth: 1))
    }
}

#Preview {
    HomeAppBar(userInitial: "J")
        .padding(.horizontal, 20)
        .background(Color.wfBackground)
}