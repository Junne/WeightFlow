import SwiftUI

/// Hero card on the home screen:
/// - Left: weight readout + green "from yesterday" pill + green CTA
/// - Right: prominent orange streak badge (🔥 N day streak)
struct CurrentWeightCard: View {
    let weight: Double
    let unit: WeightUnit
    let delta: Double?
    let streakDays: Int
    let onRecordTap: () -> Void

    var body: some View {
        CardSurface(padding: 22) {
            VStack(alignment: .leading, spacing: 0) {
                topRow

                if let deltaText = formatYesterdayDelta(delta) {
                    Text(deltaText)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.wfGreenDeep)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.wfGreenSoft)
                        .clipShape(Capsule())
                        .padding(.top, 14)
                }

                RecordCTAButton(
                    title: "Record Today's Weight",
                    icon: "plus",
                    style: .successGreen,
                    action: onRecordTap
                )
                .padding(.top, 22)
            }
        }
    }

    // MARK: - Top row (weight + streak badge)

    private var topRow: some View {
        HStack(alignment: .top) {
            WeightDisplay(weight: weight, unit: unit)
            Spacer(minLength: 8)
            StreakBadge(days: streakDays)
        }
    }

    // MARK: - Helpers

    /// Returns the green pill text "↓ X.X kg from yesterday" or nil when
    /// the delta is too small to matter.
    private func formatYesterdayDelta(_ delta: Double?) -> String? {
        guard let delta, abs(delta) > 0.05 else { return nil }
        let display = UnitConversionService.toDisplay(weightKg: abs(delta), unit: unit)
        let value = String(format: "%.1f", display)
        let arrow = delta < 0 ? "↓" : "↑"
        return "\(arrow) \(value) \(UnitConversionService.unitLabel(unit)) from yesterday"
    }
}

// MARK: - Streak badge (orange, top-right of card)

private struct StreakBadge: View {
    let days: Int

    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.wfOrange)
                Text("\(days)")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.wfOrange)
            }
            Text("day streak")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color.wfOrange)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.wfOrangeSoft)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .opacity(days > 0 ? 1 : 0)
    }
}

#Preview {
    VStack(spacing: 16) {
        CurrentWeightCard(
            weight: 72.5,
            unit: .kg,
            delta: -0.3,
            streakDays: 15,
            onRecordTap: {}
        )
        CurrentWeightCard(
            weight: 70.0,
            unit: .kg,
            delta: nil,
            streakDays: 0,
            onRecordTap: {}
        )
    }
    .padding(20)
    .background(Color.wfBackground)
}