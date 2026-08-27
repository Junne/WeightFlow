import SwiftUI

/// Sheet for picking a `HistoryFilter` and `HistorySort`. Mirrors the
/// `SoundPickerSheet` / `RepeatPickerSheet` pattern from Settings:
/// header (Cancel / title / Done), sort segmented control at top,
/// radio-style filter rows, and a Clear button at the bottom.
struct HistoryFilterSheet: View {
    @Binding var activeFilter: HistoryFilter
    @Binding var sortOrder: HistorySort
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            header

            VStack(spacing: 4) {
                Text("SORT BY")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.wfInk3)
                    .tracking(0.04 * 11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                sortControl
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            Text("FILTER")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.wfInk3)
                .tracking(0.04 * 11)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 22)
                .padding(.bottom, 4)

            VStack(spacing: 0) {
                ForEach(HistoryFilter.allCases, id: \.self) { filter in
                    filterRow(filter)
                    if filter != HistoryFilter.allCases.last {
                        Rectangle()
                            .fill(Color.wfLine)
                            .frame(height: 0.5)
                            .padding(.leading, 20)
                    }
                }
            }
            .padding(.horizontal, 16)

            Button {
                activeFilter = .all
            } label: {
                Text("Clear filters")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.wfRed)
            }
            .padding(.top, 16)
            .padding(.bottom, 24)

            Spacer()
        }
        .background(Color.wfBackground)
    }

    private var header: some View {
        HStack {
            Button("Cancel") { onDismiss() }
                .foregroundStyle(Color.wfInk3)
            Spacer()
            Text("Filter")
                .font(.system(size: 16, weight: .semibold))
            Spacer()
            Button("Done") { onDismiss() }
                .fontWeight(.semibold)
                .foregroundStyle(Color.wfBlue)
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 8)
    }

    private var sortControl: some View {
        HStack(spacing: 6) {
            ForEach(HistorySort.allCases) { sort in
                Button {
                    sortOrder = sort
                } label: {
                    Text(sort.label)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(sortOrder == sort ? .white : Color.wfInk2)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .frame(maxWidth: .infinity)
                        .background(sortOrder == sort ? Color.wfInk : Color.wfCard)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(Color.wfBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func filterRow(_ filter: HistoryFilter) -> some View {
        Button {
            activeFilter = filter
        } label: {
            HStack {
                Text(filter.label)
                    .font(.system(size: 16))
                    .foregroundStyle(Color.wfInk)
                Spacer()
                if activeFilter == filter {
                    Image(systemName: "checkmark")
                        .foregroundStyle(Color.wfBlue)
                }
            }
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    @Previewable @State var filter: HistoryFilter = .all
    @Previewable @State var sort: HistorySort = .newestFirst
    HistoryFilterSheet(activeFilter: $filter, sortOrder: $sort, onDismiss: {})
        .background(Color.wfBackground)
}