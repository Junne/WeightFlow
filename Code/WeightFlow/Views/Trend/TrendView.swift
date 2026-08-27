import SwiftUI
import SwiftData

/// Weight Trends page — full analytics view redesigned per the latest mock:
/// 3-KPI header row → "Weight over time" chart card with embedded range
/// selector → 2×2 stats grid (incl. weekly log-rate mini-chart) → optional
/// "On track for your goal!" callout.
struct TrendView: View {
    @State private var viewModel: TrendViewModel
    @State private var isShareSheetPresented = false

    init(modelContext: ModelContext) {
        _viewModel = State(initialValue: TrendViewModel(
            repository: WeightRecordRepository(context: modelContext),
            profileRepository: UserProfileRepository(context: modelContext)
        ))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                kpiRow

                ChartCard(viewModel: viewModel)

                StatsGrid(viewModel: viewModel)

                if let weeks = viewModel.goalProjectionWeeks,
                   let target = viewModel.targetWeightKg {
                    OnTrackCallout(targetKg: target, weeks: weeks)
                        .padding(.horizontal, 16)
                }
            }
            .padding(.bottom, 100)
        }
        .background(Color.wfBackground.ignoresSafeArea())
        .navigationTitle("Weight Trends")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isShareSheetPresented = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.wfBlue)
                }
                .accessibilityLabel("Share")
            }
        }
        .sheet(isPresented: $isShareSheetPresented) {
            ShareSheet(items: [TrendShareText.build(viewModel: viewModel)])
        }
        .onAppear { viewModel.refresh() }
        .onChange(of: viewModel.selectedRange) { _, _ in
            viewModel.refresh()
        }
    }

    // MARK: - KPI row (Current / Change / Lowest)

    private var kpiRow: some View {
        HStack(spacing: 10) {
            KPICard(
                iconName: "person.fill",
                iconBg: Color.wfGreenSoft, iconFg: Color.wfGreenDeep,
                label: "CURRENT",
                value: formatWeight(viewModel.currentWeightKg),
                unit: "kg",
                subtitle: "Today"
            )
            KPICard(
                iconName: "arrow.up.arrow.down",
                iconBg: Color.wfBlue.opacity(0.10), iconFg: Color.wfBlue,
                label: "CHANGE",
                value: formatSigned(viewModel.totalChangeKg),
                unit: "kg",
                subtitle: subtitleForChange
            )
            KPICard(
                iconName: "arrow.down.to.line",
                iconBg: Color.wfOrangeSoft, iconFg: Color.wfOrange,
                label: "LOWEST",
                value: formatWeight(viewModel.lowestWeightKg),
                unit: "kg",
                subtitle: "All time"
            )
        }
        .padding(.horizontal, 16)
    }

    /// "Lost" when the user is trending down (positive for goal-weight loss);
    /// empty placeholder when there's no data.
    private var subtitleForChange: LocalizedStringKey {
        guard let change = viewModel.totalChangeKg else { return "Lost" }
        return change <= 0 ? "Lost" : "Gained"
    }

    // MARK: - Formatters

    private func formatWeight(_ value: Double?) -> String {
        guard let v = value else { return "—" }
        return String(format: "%.1f", v)
    }

    private func formatSigned(_ value: Double?) -> String {
        guard let v = value else { return "—" }
        let sign = v >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.1f", v))"
    }
}

// MARK: - Chart card (with embedded range selector)

private struct ChartCard: View {
    @Bindable var viewModel: TrendViewModel

    var body: some View {
        CardSurface(padding: 18) {
            VStack(alignment: .leading, spacing: 12) {
                header
                TimeRangeSelector(selection: $viewModel.selectedRange)
                TrendChart(
                    points: viewModel.chartPoints,
                    height: 180,
                    lineColor: Color.wfGreen
                )
                if !viewModel.axisLabels.isEmpty {
                    ChartAxisLabels(labels: viewModel.axisLabels)
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Weight over time")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.wfInk3)

                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text(formatAvg(viewModel.averageWeightKg))
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(Color.wfInk)
                        .kerning(-0.02 * 36)
                        .monospacedDigit()
                    Text("kg")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color.wfInk3)
                }
            }

            Spacer()

            if let delta = viewModel.totalChangeKg {
                deltaPill(delta)
            }
        }
    }

    @ViewBuilder
    private func deltaPill(_ delta: Double) -> some View {
        let isDown = delta < 0
        HStack(spacing: 3) {
            Image(systemName: "arrow.up.right")
                .font(.system(size: 11, weight: .bold))
                .rotationEffect(.degrees(isDown ? -45 : 45))
            Text(formatSigned(delta))
                .font(.system(size: 13, weight: .semibold))
                .monospacedDigit()
            Text("kg")
                .font(.system(size: 11, weight: .medium))
        }
        .foregroundStyle(isDown ? Color.wfGreenDeep : Color.wfRed)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(isDown ? Color.wfGreenSoft : Color.wfRedSoft)
        .clipShape(Capsule())
    }

    private func formatAvg(_ value: Double?) -> String {
        guard let v = value else { return "—" }
        return String(format: "%.1f", v)
    }

    private func formatSigned(_ value: Double) -> String {
        let sign = value >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.1f", value))"
    }
}

// MARK: - 2×2 stats grid

private struct StatsGrid: View {
    @Bindable var viewModel: TrendViewModel

    var body: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10)
            ],
            spacing: 10
        ) {
            StatsCard(
                icon: "chart.line.uptrend.xyaxis",
                value: formatSigned(viewModel.avgWeeklyChangeKg),
                unit: "kg",
                label: "Weekly avg change",
                subtitle: "Per week on average",
                style: .purple
            )
            StatsCard(
                icon: "checkmark.circle",
                value: "\(Int((viewModel.loggingConsistency * 100).rounded()))",
                unit: "%",
                label: "Consistency",
                subtitle: "Days logged this month",
                style: .orange
            )
            StatsCard(
                icon: "flame.fill",
                value: "\(viewModel.bestStreak)",
                unit: "d",
                label: "Best streak",
                subtitle: "Consecutive days logged",
                style: .red
            )
            WeeklyLogRateCard(weekDays: viewModel.weeklyLogRate)
        }
        .padding(.horizontal, 16)
    }

    private func formatSigned(_ value: Double?) -> String {
        guard let v = value else { return "—" }
        let sign = v >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", v))"
    }
}

#Preview {
    TrendView(modelContext: WeightFlowPreview.context)
}