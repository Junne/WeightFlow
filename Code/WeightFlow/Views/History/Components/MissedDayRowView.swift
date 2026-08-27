import SwiftUI

/// Dashed-border placeholder row for days with no record.
struct MissedDayRowView: View {
    let date: Date

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("— : —")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.wfInk4)
                    .monospacedDigit()

                Text("No record")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.wfInk3)
                    .kerning(-0.01 * 18)

                Text("Missed a day · streak paused")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.wfInk3)
                    .padding(.top, 4)
            }

            Spacer(minLength: 0)

            Text("Skip")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.wfInk3)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.wfBackground)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .padding(14)
        .background(Color.wfCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.wfLine, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
        )
    }
}

#Preview {
    MissedDayRowView(date: .now)
        .padding()
        .background(Color.wfBackground)
}