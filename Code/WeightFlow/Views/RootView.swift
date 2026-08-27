import SwiftUI
import SwiftData

/// Root tab navigation. HomeView is the first tab; TrendView, HistoryView,
/// SettingsView fill the rest as they're implemented.
struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack { HomeView(modelContext: modelContext) }
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(AppTab.home)

            NavigationStack { TrendView(modelContext: modelContext) }
                .tabItem { Label("Trends", systemImage: "chart.line.uptrend.xyaxis") }
                .tag(AppTab.trends)

            NavigationStack { HistoryView() }
                .tabItem { Label("History", systemImage: "clock.fill") }
                .tag(AppTab.history)

            NavigationStack { SettingsView(modelContext: modelContext) }
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(AppTab.settings)
        }
    }
}

/// Tabs that other views can request a switch to.
enum AppTab: Hashable {
    case home, trends, history, settings
}

private struct PlaceholderView: View {
    let title: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "hammer.fill")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text("Coming soon")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(UIColor.systemGroupedBackground))
        .navigationTitle(title)
    }
}

#Preview {
    RootView()
        .modelContainer(for: WeightRecord.self, inMemory: true)
}