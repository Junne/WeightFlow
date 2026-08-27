import SwiftUI
import SwiftData

/// Container view that owns `RecordViewModel` and switches between
/// the input screen and the motivation screen.
struct RecordSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: RecordViewModel

    /// New-record mode (used by Home's CTA + add buttons).
    init(modelContext: ModelContext) {
        let repository = WeightRecordRepository(context: modelContext)
        _viewModel = State(initialValue: RecordViewModel(repository: repository))
    }

    /// Edit mode (used by History row taps). Pre-fills the form from the
    /// given record; `save()` updates in place.
    init(modelContext: ModelContext, record: WeightRecord) {
        let repository = WeightRecordRepository(context: modelContext)
        _viewModel = State(initialValue: RecordViewModel(
            repository: repository,
            editing: record
        ))
    }

    var body: some View {
        Group {
            if viewModel.savedRecord != nil {
                MotivationView(viewModel: viewModel) {
                    dismiss()
                }
            } else {
                WeightInputView(viewModel: viewModel) {
                    dismiss()
                }
            }
        }
        .interactiveDismissDisabled(viewModel.savedRecord != nil)
        .onChange(of: viewModel.didFinishEdit) { _, finished in
            if finished { dismiss() }
        }
    }
}

#Preview {
    RecordSheet(modelContext: WeightFlowPreview.context)
}