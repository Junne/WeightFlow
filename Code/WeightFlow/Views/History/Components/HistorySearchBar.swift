import SwiftUI

/// Plain rounded search field with optional focus binding.
struct HistorySearchBar: View {
    @Binding var query: String
    var focus: FocusState<Bool>.Binding

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(Color.wfInk3)

            TextField("Search notes, dates, weights", text: $query)
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Color.wfInk)
                .textFieldStyle(.plain)
                .focused(focus)

            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(Color.wfInk4)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(Color.wfBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

#Preview {
    @Previewable @State var q: String = "morning"
    VStack {
        HistorySearchBar(query: $q, focus: FocusState<Bool>().projectedValue)
    }
    .padding()
    .background(Color.wfCard)
}