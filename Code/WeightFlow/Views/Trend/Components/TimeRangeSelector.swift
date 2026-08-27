import SwiftUI

/// Segmented control for picking a time range (7D / 30D / 90D / 1Y).
/// iOS 17 segmented-control look built on top of `TrendRange`.
struct TimeRangeSelector: View {
    @Binding var selection: TrendRange

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TrendRange.allCases, id: \.self) { range in
                segmentButton(for: range)
            }
        }
        .padding(3)
        .background(Color.wfBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    @ViewBuilder
    private func segmentButton(for range: TrendRange) -> some View {
        Button {
            selection = range
        } label: {
            Text(range.label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(textColor(for: range))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 7)
                .background(segmentBackground(for: range))
        }
        .buttonStyle(.plain)
    }

    private func textColor(for range: TrendRange) -> Color {
        selection == range ? Color.wfInk : Color.wfInk2
    }

    @ViewBuilder
    private func segmentBackground(for range: TrendRange) -> some View {
        if selection == range {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.wfCard)
                .shadow(color: .black.opacity(0.08), radius: 3, x: 0, y: 1)
        }
    }
}

#Preview {
    @Previewable @State var selection: TrendRange = .month
    TimeRangeSelector(selection: $selection)
        .padding()
        .background(Color.wfBackground)
}