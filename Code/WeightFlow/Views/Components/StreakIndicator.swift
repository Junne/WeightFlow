import SwiftUI

/// "🔥 N days streak" indicator with soft orange flame icon.
struct StreakIndicator: View {
    let days: Int

    var body: some View {
        HStack(spacing: 5) {
            ZStack {
                Circle()
                    .fill(Color.wfOrangeSoft)
                    .frame(width: 18, height: 18)
                Image(systemName: "flame.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color.wfOrange)
            }
            Text("\(days) days streak")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.wfInk2)
                .monospacedDigit()
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        StreakIndicator(days: 15)
        StreakIndicator(days: 0)
    }
    .padding()
}