import SwiftUI

/// Card-style group container that mirrors iOS Settings list appearance.
struct SettingsGroup<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            content()
        }
        .background(Color.wfCard)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.wfLine.opacity(0.5), lineWidth: 0.5)
        )
    }
}

#Preview {
    VStack(spacing: 0) {
        SettingsGroup {
            Text("Row 1").padding()
            Text("Row 2").padding()
        }
    }
    .padding()
    .background(Color.wfBackground)
}