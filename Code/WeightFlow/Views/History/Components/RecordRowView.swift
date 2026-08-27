import SwiftUI

/// Card row for a single weight record inside the History list.
struct RecordRowView: View {
    let record: WeightRecord
    let delta: Double?
    let weightUnit: WeightUnit
    let onTap: () -> Void

    var body: some View {
        Button {
            onTap()
        } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(timeText)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.wfInk3)
                        .monospacedDigit()

                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        Text(weightText)
                            .font(.system(size: 26, weight: .bold))
                            .foregroundStyle(Color.wfInk)
                            .kerning(-0.025 * 26)
                            .monospacedDigit()
                        Text(UnitConversionService.unitLabel(weightUnit))
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Color.wfInk3)
                    }

                    if let note = record.note, !note.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "square.and.pencil")
                                .font(.system(size: 11))
                                .foregroundStyle(Color.wfInk3)
                            Text(note)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Color.wfInk3)
                                .lineLimit(1)
                        }
                        .padding(.top, 4)
                    }
                }

                Spacer(minLength: 0)

                if let delta {
                    ChangePill(delta: delta)
                }
            }
            .padding(14)
        }
        .buttonStyle(.plain)
        .background(Color.wfCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 2, x: 0, y: 1)
    }

    private var timeText: String {
        record.date.formatted(date: .omitted, time: .shortened)
    }

    private var weightText: String {
        let display = UnitConversionService.toDisplay(weightKg: record.weight, unit: weightUnit)
        return String(format: "%.1f", display)
    }
}

#Preview {
    VStack(spacing: 12) {
        RecordRowView(
            record: WeightRecord(weight: 72.5, note: "Morning run 5km"),
            delta: -0.3,
            weightUnit: .kg,
            onTap: {}
        )
        RecordRowView(
            record: WeightRecord(weight: 73.0, note: nil),
            delta: 0.2,
            weightUnit: .kg,
            onTap: {}
        )
    }
    .padding()
    .background(Color.wfBackground)
}