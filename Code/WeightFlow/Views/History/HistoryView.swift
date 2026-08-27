import SwiftUI
import SwiftData

/// History page — large-title navigation with month picker, search,
/// week strip, filter chips, per-day record groups, and monthly summary.
///
/// Dead buttons wired:
/// - Search magnifier → focuses the search TextField
/// - Filter slider → opens `HistoryFilterSheet`
/// - Record row tap → opens `RecordSheet` in **edit** mode
/// - Record row swipe → delete
struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WeightRecord.date, order: .reverse) private var records: [WeightRecord]
    @State private var viewModel = HistoryViewModel()
    @State private var showingFilterSheet = false
    @State private var pendingDelete: WeightRecord?
    @State private var selectedDate: Date = Calendar.current.startOfDay(for: .now)
    @FocusState private var searchFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        HistorySearchBar(query: $viewModel.searchQuery, focus: $searchFocused)
                            .padding(.horizontal, 16)
                            .padding(.top, 8)

                        CalendarWeekStrip(
                            selectedDate: $selectedDate,
                            loggedDates: loggedDaySet,
                            referenceDate: .now
                        )
                        .padding(.horizontal, 16)
                        .padding(.top, 18)

                        HistoryFilterChips(activeFilter: $viewModel.activeFilter)
                            .padding(.top, 16)

                        recordList
                            .padding(.horizontal, 16)
                            .padding(.top, 22)
                            .padding(.bottom, 100)
                    }
                }
                .background(Color.wfBackground.ignoresSafeArea())
                .onChange(of: selectedDate) { _, newDate in
                    withAnimation(.easeInOut) {
                        proxy.scrollTo(newDate, anchor: .top)
                    }
                }
                .navigationTitle("History")
                .navigationBarTitleDisplayMode(.large)
                .toolbar { toolbarContent }
                .sheet(item: $editingRecord) { record in
                    RecordSheet(modelContext: modelContext, record: record)
                        .onDisappear {
                            // Refresh after edit / delete to reflect store changes.
                        }
                }
                .sheet(isPresented: $showingFilterSheet) {
                    HistoryFilterSheet(
                        activeFilter: $viewModel.activeFilter,
                        sortOrder: $viewModel.sortOrder
                    ) {
                        showingFilterSheet = false
                    }
                    .presentationDetents([.medium])
                }
                .confirmationDialog(
                    "Delete this record?",
                    isPresented: deleteDialogBinding,
                    presenting: pendingDelete
                ) { record in
                    Button("Delete", role: .destructive) {
                        deleteRecord(record)
                        pendingDelete = nil
                    }
                    Button("Cancel", role: .cancel) {
                        pendingDelete = nil
                    }
                } message: { _ in
                    Text("This action cannot be undone.")
                }
            }
        }
    }

    /// Binds `pendingDelete` to a `Bool` for `.confirmationDialog`.
    private var deleteDialogBinding: Binding<Bool> {
        Binding(
            get: { pendingDelete != nil },
            set: { if !$0 { pendingDelete = nil } }
        )
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            HStack(spacing: 4) {
                Button {
                    viewModel.goToPrevMonth()
                } label: {
                    Image(systemName: "chevron.left")
                }
                Text(viewModel.shortMonthLabel)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.wfBlue)
                Button {
                    viewModel.goToNextMonth()
                } label: {
                    Image(systemName: "chevron.right")
                }
            }
            .foregroundStyle(Color.wfBlue)
        }

        ToolbarItem(placement: .topBarTrailing) {
            HStack(spacing: 12) {
                Button {
                    searchFocused = true
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18, weight: .semibold))
                }
                Button {
                    showingFilterSheet = true
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 18, weight: .semibold))
                }
            }
            .foregroundStyle(Color.wfBlue)
        }
    }

    // MARK: - List

    @ViewBuilder
    private var recordList: some View {
        let groups = viewModel.groups(from: records)
        if groups.isEmpty {
            emptyState
        } else {
            VStack(spacing: 14) {
                ForEach(groups) { group in
                    dateGroupSection(group)
                }

                MonthSummaryCard(
                    summary: viewModel.summary(from: records),
                    weightUnit: .kg
                )
            }
        }
    }

    @ViewBuilder
    private func dateGroupSection(_ group: DateGroup) -> some View {
        VStack(spacing: 0) {
            DateGroupLabel(
                date: group.date,
                isToday: Calendar.current.isDateInToday(group.date),
                averageKg: group.averageKg,
                weightUnit: .kg
            )

            VStack(spacing: 8) {
                ForEach(group.records) { record in
                    RecordRowView(
                        record: record,
                        delta: group.deltaKg,
                        weightUnit: .kg,
                        onTap: {
                            editingRecord = record
                        }
                    )
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            pendingDelete = record
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
            .padding(.top, 4)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.wfInk4)
            Text("No records")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.wfInk3)
            Text("Tap the + on Home to add your first record")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.wfInk3)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }

    // MARK: - Derived

    private var loggedDaySet: Set<Date> {
        Set(records.map { Calendar.current.startOfDay(for: $0.date) })
    }

    // MARK: - Sheet state

    @State private var editingRecord: WeightRecord?

    // MARK: - Actions

    private func deleteRecord(_ record: WeightRecord) {
        do {
            try WeightRecordRepository(context: modelContext).delete(record)
        } catch {
            print("[History] delete failed: \(error)")
        }
    }
}

#Preview {
    HistoryView()
        .modelContainer(for: WeightRecord.self, inMemory: true)
}