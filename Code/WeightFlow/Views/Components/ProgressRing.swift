import SwiftUI

/// Circular progress ring with centered text.
/// Used by Goal Progress card and Celebration.
struct ProgressRing: View {
    let percent: Double          // 0...1
    let centerTitle: LocalizedStringKey
    let centerSubtitle: LocalizedStringKey
    var lineWidth: CGFloat = 8
    var size: CGFloat = 88
    var trackColor: Color = Color.wfBackground
    var progressColor: Color = Color.wfGreen

    var body: some View {
        ZStack {
            Circle()
                .stroke(trackColor, lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: max(0, min(1, percent)))
                .stroke(
                    progressColor,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 1.2), value: percent)

            VStack(spacing: -2) {
                Text(centerTitle)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.wfInk)
                    .kerning(-0.02 * 20)
                    .monospacedDigit()
                Text(centerSubtitle)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(Color.wfInk3)
                    .textCase(.uppercase)
                    .kerning(0.06 * 9)
            }
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    HStack(spacing: 20) {
        ProgressRing(percent: 0.75, centerTitle: "75%", centerSubtitle: "Done")
        ProgressRing(percent: 0.30, centerTitle: "30%", centerSubtitle: "Done")
        ProgressRing(percent: 1.00, centerTitle: "100%", centerSubtitle: "Done")
    }
    .padding()
    .background(Color.wfBackground)
}