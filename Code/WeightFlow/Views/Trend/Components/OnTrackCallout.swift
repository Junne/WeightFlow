import SwiftUI

/// Predictive callout: "On track for your goal!" with the projected weeks
/// to reach `targetWeightKg`. Shown only when both `targetWeightKg` and
/// `goalProjectionWeeks` are non-nil.
struct OnTrackCallout: View {
    let targetKg: Double
    let weeks: Int

    private var formattedTarget: String {
        String(format: "%.0f", targetKg)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            iconBadge
            VStack(alignment: .leading, spacing: 4) {
                Text("On track for your goal!")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                Text(calloutBody)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [Color.wfIndigo, Color.wfIndigoDeep],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.wfIndigo.opacity(0.30), radius: 12, x: 0, y: 6)
    }

    private var calloutBody: String {
        String(
            localized: "At this rate you will reach %1$@ kg in approximately %2$lld weeks.",
            defaultValue: "At this rate you will reach \(formattedTarget) kg in approximately \(weeks) weeks."
        )
        .replacingOccurrences(of: "%1$@", with: formattedTarget)
        .replacingOccurrences(of: "%2$lld", with: "\(weeks)")
    }

    private var iconBadge: some View {
        Image(systemName: "star.fill")
            .font(.system(size: 20, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: 48, height: 48)
            .background(Color.white.opacity(0.18))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

#Preview {
    OnTrackCallout(targetKg: 70, weeks: 5)
        .padding(16)
        .background(Color.wfBackground)
}