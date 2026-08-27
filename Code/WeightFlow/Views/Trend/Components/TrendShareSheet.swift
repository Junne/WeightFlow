import SwiftUI
import UIKit

/// Native iOS share sheet via `UIActivityViewController`. Wraps any
/// shareable payload (text, image, URL) into the standard system share UI.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

/// Builds the human-readable text export for the Trends screen.
/// Single-line summary plus a per-record log suitable for pasting into
/// Notes / Messages / Mail.
enum TrendShareText {
    @MainActor
    static func build(viewModel: TrendViewModel) -> String {
        let range = viewModel.selectedRange.label
        let lines: [String] = [
            "WeightFlow — \(range) trends",
            "",
            "Current: \(formatWeight(viewModel.currentWeightKg))",
            "Change: \(formatSigned(viewModel.totalChangeKg)) kg",
            "Lowest: \(formatWeight(viewModel.lowestWeightKg))",
            "Average: \(formatWeight(viewModel.averageWeightKg)) kg",
            "Weekly avg change: \(formatSigned(viewModel.avgWeeklyChangeKg)) kg",
            "Consistency: \(Int((viewModel.loggingConsistency * 100).rounded()))%",
            "Best streak: \(viewModel.bestStreak) day\(viewModel.bestStreak == 1 ? "" : "s")",
            "",
            "Records (\(viewModel.records.count)):"
        ]

        let dateFmt = DateFormatters.shortMonthDay
        let recordLines = viewModel.records
            .sorted(by: { $0.date < $1.date })
            .map { rec in
                let weightStr = String(format: "%.1f kg", rec.weight)
                let dateStr = dateFmt.string(from: rec.date)
                let note = rec.note.map { " — \($0)" } ?? ""
                return "  • \(dateStr): \(weightStr)\(note)"
            }

        return (lines + recordLines).joined(separator: "\n")
    }

    private static func formatWeight(_ value: Double?) -> String {
        guard let v = value else { return "—" }
        return String(format: "%.1f kg", v)
    }

    private static func formatSigned(_ value: Double?) -> String {
        guard let v = value else { return "—" }
        let sign = v >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", v))"
    }
}