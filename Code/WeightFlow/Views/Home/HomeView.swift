import SwiftUI
import SwiftData

/// Home dashboard — the first tab. Composes greeting, current weight card,
/// 30-day trend preview, and goal progress card. All data is fetched from
/// SwiftData via `HomeViewModel.refresh()`.
struct HomeView: View {
    @State private var viewModel: HomeViewModel
    @State private var showingRecord = false
    @Environment(\.modelContext) private var modelContext

    init(modelContext: ModelContext) {
        let recordRepo = WeightRecordRepository(context: modelContext)
        let profileRepo = UserProfileRepository(context: modelContext)
        _viewModel = State(initialValue: HomeViewModel(
            recordRepository: recordRepo,
            profileRepository: profileRepo
        ))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HomeAppBar(userInitial: viewModel.userInitial)
                    .padding(.horizontal, 20)

                CurrentWeightCard(
                    weight: viewModel.currentWeightKg,
                    unit: viewModel.weightUnit,
                    delta: viewModel.dailyDeltaKg,
                    streakDays: viewModel.streakDays,
                    onRecordTap: { showingRecord = true }
                )

                if viewModel.hasAnyRecord {
                    TrendPreviewCard(
                        points: viewModel.chartPoints,
                        dateLabels: viewModel.chartDateLabels
                    )

                    if viewModel.hasGoal {
                        GoalProgressCard(
                            progressPercent: viewModel.goalProgress,
                            current: viewModel.currentWeightKg,
                            target: viewModel.targetWeightKg ?? viewModel.currentWeightKg,
                            unit: viewModel.weightUnit
                        )
                        .padding(.bottom, 100)  // breathing room above tab bar
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .background(Color.wfBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task {
            viewModel.refresh()
        }
        .onChange(of: showingRecord) { _, isPresented in
            if !isPresented {
                viewModel.refresh()
            }
        }
        .sheet(isPresented: $showingRecord) {
            RecordSheet(modelContext: modelContext)
        }
    }
}

#Preview {
    HomeView(modelContext: WeightFlowPreview.context)
}