import SwiftUI

/// Evenly-spaced date labels for a chart's X axis (typically 4 labels).
struct ChartAxisLabels: View {
    let labels: [String]

    var body: some View {
        HStack {
            ForEach(labels.indices, id: \.self) { i in
                Text(labels[i])
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.wfInk3)
                    .monospacedDigit()
                if i < labels.count - 1 {
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(.top, 6)
    }
}

#Preview {
    ChartAxisLabels(labels: ["Aug 27", "Sep 6", "Sep 16", "Sep 25"])
        .padding()
        .background(Color.white)
}