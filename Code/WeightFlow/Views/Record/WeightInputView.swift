import SwiftUI
import SwiftData

/// Top-level "Record Weight" sheet content (the input screen).
/// Hosts form state via `RecordViewModel` and emits `onCancel` for dismissal.
struct WeightInputView: View {
    @Bindable var viewModel: RecordViewModel
    let onCancel: () -> Void

    @State private var showingDatePicker = false
    @State private var showingTimePicker = false
    @FocusState private var weightFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            navBar
            content
            bottomCTA
        }
        .background(Color.wfBackground.ignoresSafeArea())
        .sheet(isPresented: $showingDatePicker) {
            DatePickerSheet(
                title: "Select Date",
                selection: viewModel.date,
                mode: .date,
                onConfirm: { newDate in
                    viewModel.date = newDate
                    showingDatePicker = false
                },
                onCancel: { showingDatePicker = false }
            )
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showingTimePicker) {
            DatePickerSheet(
                title: "Select Time",
                selection: viewModel.date,
                mode: .time,
                onConfirm: { newDate in
                    viewModel.date = newDate
                    showingTimePicker = false
                },
                onCancel: { showingTimePicker = false }
            )
            .presentationDetents([.medium])
        }
    }

    // MARK: - Nav

    private var navBar: some View {
        HStack {
            Button {
                onCancel()
            } label: {
                Text("Cancel")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.wfInk3)
            }
            .buttonStyle(.plain)

            Spacer()

            Text("Record Weight")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.wfInk)

            Spacer()

            Color.clear.frame(width: 60, height: 1)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 14)
    }

    // MARK: - Scroll content

    private var content: some View {
        ScrollView {
            VStack(spacing: 14) {
                WeightInputCard(
                    weight: $viewModel.weight,
                    isFocused: $weightFocused
                )

                ListGroup {
                    DateTimeRow(
                        icon: "calendar",
                        iconColor: Color.wfGreen,
                        label: "Date",
                        value: viewModel.date.formatted(date: .long, time: .omitted),
                        action: { showingDatePicker = true }
                    )
                    Rectangle()
                        .fill(Color.wfLine)
                        .frame(height: 0.5)
                        .padding(.leading, 56)
                    DateTimeRow(
                        icon: "clock",
                        iconColor: Color.wfBlue,
                        label: "Time",
                        value: viewModel.date.formatted(date: .omitted, time: .shortened),
                        action: { showingTimePicker = true }
                    )
                }

                ListGroup {
                    NoteRow(text: $viewModel.note)
                }

                sectionLabel("Quick Tags")

                QuickTagsRow(
                    selected: viewModel.selectedTags,
                    onToggle: viewModel.toggleTag
                )

                if let err = viewModel.lastError {
                    Text(err)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.wfRed)
                        .padding(.top, 8)
                }

                Spacer(minLength: 80)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(Color.wfInk3)
            .textCase(.uppercase)
            .kerning(0.06 * 13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 22)
            .padding(.bottom, 10)
            .padding(.horizontal, 4)
    }

    // MARK: - Bottom CTA

    private var bottomCTA: some View {
        Button {
            weightFocused = false
            viewModel.save()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "checkmark")
                    .font(.system(size: 18, weight: .semibold))
                Text("Complete Record")
                    .font(.system(size: 17, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(Color.wfInkSolid)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.3), radius: 12, x: 0, y: 6)
        }
        .buttonStyle(.plain)
        .disabled(!viewModel.canSave)
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 28)
        .background(.ultraThinMaterial)
    }
}

// MARK: - Sub-views (private)

private struct WeightInputCard: View {
    @Binding var weight: Double
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        CardSurface(padding: 28) {
            VStack(spacing: 14) {
                Text("Today's Weight")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.wfInk3)
                    .textCase(.uppercase)
                    .kerning(0.08 * 13)

                HStack(spacing: 14) {
                    StepperButton(icon: "minus") {
                        weight = max(20, weight - 0.1)
                    }

                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        TextField(
                            "0.0",
                            value: $weight,
                            format: .number.precision(.fractionLength(1))
                        )
                        .font(.system(size: 76, weight: .bold))
                        .foregroundStyle(Color.wfInk)
                        .kerning(-0.04 * 76)
                        .multilineTextAlignment(.center)
                        .focused(isFocused)
                        .frame(minWidth: 180)

                        Text("kg")
                            .font(.system(size: 26, weight: .medium))
                            .foregroundStyle(Color.wfInk3)
                            .kerning(-0.01 * 26)
                    }

                    StepperButton(icon: "plus") {
                        weight = min(300, weight + 0.1)
                    }
                }
            }
        }
    }
}

private struct StepperButton: View {
    let icon: String
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.wfInk2)
                .frame(width: 40, height: 40)
                .background(Color.wfBackground)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

private struct ListGroup<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            content()
        }
        .background(Color.wfCard)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 2, x: 0, y: 1)
    }
}

private struct DateTimeRow: View {
    let icon: String
    let iconColor: Color
    let label: String
    let value: String
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 12) {
                IconBadge(icon: icon, color: iconColor)
                Text(label)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.wfInk3)
                    .frame(width: 50, alignment: .leading)
                Spacer()
                Text(value)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.wfInk)
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.wfInk4)
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 18)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct NoteRow: View {
    @Binding var text: String

    var body: some View {
        HStack(spacing: 12) {
            IconBadge(icon: "square.and.pencil", color: Color.wfOrange)
            Text("Note")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.wfInk3)
                .frame(width: 50, alignment: .leading)
            TextField("Add note", text: $text)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(text.isEmpty ? Color.wfInk3 : Color.wfInk)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 18)
    }
}

private struct IconBadge: View {
    let icon: String
    let color: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(0.12))
                .frame(width: 30, height: 30)
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(color)
        }
    }
}

private struct QuickTagsRow: View {
    let selected: Set<QuickTag>
    let onToggle: (QuickTag) -> Void

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(QuickTag.allCases) { tag in
                QuickTagChip(
                    tag: tag,
                    isSelected: selected.contains(tag),
                    onTap: { onToggle(tag) }
                )
            }
        }
        .padding(.horizontal, 4)
    }
}

private struct QuickTagChip: View {
    let tag: QuickTag
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button {
            onTap()
        } label: {
            HStack(spacing: 5) {
                Image(systemName: isSelected ? "checkmark" : tag.iconName)
                    .font(.system(size: 13, weight: isSelected ? .bold : .regular))
                Text(tag.label)
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundStyle(isSelected ? Color.wfGreenDeep : Color.wfInk2)
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .background(isSelected ? Color.wfGreenSoft : Color.wfCard)
            .overlay(
                Capsule()
                    .stroke(isSelected ? Color.clear : Color.wfLine, lineWidth: 1)
            )
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Simple wrapping flow layout for the tag row.
private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if rowWidth + size.width > maxWidth, rowWidth > 0 {
                totalHeight += rowHeight + spacing
                rowWidth = size.width + spacing
                rowHeight = size.height
            } else {
                rowWidth += size.width + spacing
                rowHeight = max(rowHeight, size.height)
            }
        }
        totalHeight += rowHeight
        return CGSize(width: maxWidth.isFinite ? maxWidth : rowWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x: CGFloat = bounds.minX
        var y: CGFloat = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

/// Bottom-sheet style date/time picker (uses native DatePicker).
private struct DatePickerSheet: View {
    let title: String
    let selection: Date
    let mode: Mode
    let onConfirm: (Date) -> Void
    let onCancel: () -> Void

    enum Mode { case date, time }

    @State private var picked: Date

    init(
        title: String,
        selection: Date,
        mode: Mode,
        onConfirm: @escaping (Date) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.title = title
        self.selection = selection
        self.mode = mode
        self.onConfirm = onConfirm
        self.onCancel = onCancel
        self._picked = State(initialValue: selection)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Cancel") { onCancel() }
                    .foregroundStyle(Color.wfInk3)
                Spacer()
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Button("Done") { onConfirm(picked) }
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.wfBlue)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 8)

            DatePicker(
                "",
                selection: $picked,
                displayedComponents: mode == .date ? [.date] : [.hourAndMinute]
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .padding(.horizontal, 8)
        }
        .background(Color.wfBackground)
    }
}

#Preview {
    WeightInputView(
        viewModel: RecordViewModel(
            repository: WeightRecordRepository(context: WeightFlowPreview.context)
        ),
        onCancel: {}
    )
}