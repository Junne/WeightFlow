import SwiftUI

/// Horizontally scrollable row of filter chips for the History list.
struct HistoryFilterChips: View {
    @Binding var activeFilter: HistoryFilter

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(HistoryFilter.allCases) { filter in
                    chip(for: filter)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    @ViewBuilder
    private func chip(for filter: HistoryFilter) -> some View {
        let isActive = activeFilter == filter
        Button {
            activeFilter = filter
        } label: {
            Text(filter.label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isActive ? Color.white : Color.wfInk2)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isActive ? Color.wfInk : Color.wfCard)
                .overlay(
                    Capsule()
                        .stroke(isActive ? Color.clear : Color.wfLine, lineWidth: 1)
                )
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    @Previewable @State var filter: HistoryFilter = .all
    HistoryFilterChips(activeFilter: $filter)
        .background(Color.wfBackground)
}