import SwiftUI

/// Primary CTA button. Two visual styles:
/// - `.primaryBlack` — used for Home "Record Today's Weight"
/// - `.successGreen` — used for Celebration "Done"
struct RecordCTAButton: View {
    enum Style {
        case primaryBlack
        case successGreen
    }

    let title: LocalizedStringKey
    var icon: String? = nil
    let style: Style
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(backgroundFill)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: shadowColor, radius: 12, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }

    private var backgroundFill: Color {
        switch style {
        case .primaryBlack: return Color.wfInkSolid
        case .successGreen: return Color.wfGreen
        }
    }

    private var shadowColor: Color {
        switch style {
        case .primaryBlack: return .black.opacity(0.25)
        case .successGreen: return Color.wfGreen.opacity(0.45)
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        RecordCTAButton(
            title: "Record Today's Weight",
            icon: "plus",
            style: .primaryBlack,
            action: {}
        )
        RecordCTAButton(
            title: "Done",
            icon: "checkmark",
            style: .successGreen,
            action: {}
        )
    }
    .padding()
    .background(Color.wfBackground)
}