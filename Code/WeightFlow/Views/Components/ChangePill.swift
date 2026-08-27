import SwiftUI

/// Green/red/gray delta capsule.
/// Direction is interpreted as weight change:
/// - Loss (delta < 0) → green pill with UP arrow (progress going up)
/// - Gain (delta > 0) → red pill with DOWN arrow
/// - Flat → gray pill with minus + "Same"
struct ChangePill: View {
    let delta: Double          // signed value (e.g. kg)
    var unit: String = "kg"

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: iconName)
                .font(.system(size: 10, weight: .bold))
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .monospacedDigit()
        }
        .foregroundStyle(foregroundColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(backgroundFill)
        .clipShape(Capsule())
    }

    private var isFlat: Bool { abs(delta) <= 0.05 }
    private var isLoss: Bool { delta < -0.05 }

    private var iconName: String {
        if isFlat { return "minus" }
        return isLoss ? "arrow.up" : "arrow.down"
    }

    private var label: String {
        if isFlat { return "Same" }
        let sign = delta < 0 ? "-" : "+"
        return "\(sign)\(String(format: "%.1f", abs(delta))) \(unit)"
    }

    private var foregroundColor: Color {
        if isFlat { return Color.wfInk3 }
        return isLoss ? Color.wfGreenDeep : Color.wfRed
    }

    private var backgroundFill: Color {
        if isFlat { return Color.wfBackground }
        return isLoss ? Color.wfGreenSoft : Color.wfRedSoft
    }
}

#Preview {
    VStack(spacing: 12) {
        ChangePill(delta: -0.3)
        ChangePill(delta: 0.5)
        ChangePill(delta: 0)
    }
    .padding()
}