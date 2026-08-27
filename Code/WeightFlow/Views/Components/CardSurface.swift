import SwiftUI

/// Generic white card container with 22px corner radius and soft shadow.
/// Used as the surface for every elevated card across the app.
struct CardSurface<Content: View>: View {
    let padding: CGFloat
    let radius: CGFloat
    @ViewBuilder let content: () -> Content

    init(
        padding: CGFloat = 22,
        radius: CGFloat = 22,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.padding = padding
        self.radius = radius
        self.content = content
    }

    var body: some View {
        content()
            .padding(padding)
            .background(Color.wfCard)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
    }
}

#Preview {
    VStack(spacing: 16) {
        CardSurface {
            Text("Default padding (22)")
        }
        CardSurface(padding: 18) {
            Text("Tighter padding (18)")
        }
    }
    .padding()
    .background(Color.wfBackground)
}