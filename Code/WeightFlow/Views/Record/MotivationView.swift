import SwiftUI

/// Success screen shown after a record is saved.
/// Displays the animated check, motivational quote, and a Done CTA.
struct MotivationView: View {
    @Bindable var viewModel: RecordViewModel
    let onDone: () -> Void

    var body: some View {
        ZStack {
            backgroundGradient

            ConfettiLayer()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer().frame(height: 90)

                AchievementTag()

                Spacer().frame(height: 24)

                AnimatedCheck()
                    .frame(width: 200, height: 200)

                Spacer().frame(height: 28)

                titleBlock

                Spacer().frame(height: 28)

                if let quote = viewModel.quote {
                    QuoteView(text: quote.text)
                        .padding(.horizontal, 32)
                }

                Spacer()
            }

            VStack {
                Spacer()
                doneButton
            }
        }
    }

    // MARK: - Title

    private var titleBlock: some View {
        VStack(spacing: 8) {
            Text("Record Complete!")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(Color.wfInk)
                .kerning(-0.025 * 32)

            Text("You're building a healthier you, one weigh-in at a time.")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color.wfInk3)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color.wfCelebrationGradientStart,
                Color.wfCelebrationGradientMid,
                Color.wfCelebrationGradientEnd
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    // MARK: - CTA

    private var doneButton: some View {
        VStack(spacing: 10) {
            Button(action: {
                viewModel.reset()
                onDone()
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 18, weight: .semibold))
                    Text("Done")
                        .font(.system(size: 17, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .background(Color.wfGreen)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: Color.wfGreen.opacity(0.45), radius: 12, x: 0, y: 6)
            }
            .buttonStyle(.plain)

            Button(action: {
                viewModel.reset()
                onDone()
            }) {
                HStack(spacing: 5) {
                    Text("View Your Progress")
                        .font(.system(size: 14, weight: .semibold))
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(Color.wfGreenDeep)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 28)
    }
}

// MARK: - Sub-views

private struct AchievementTag: View {
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "star.fill")
                .font(.system(size: 12, weight: .bold))
            Text("Achievement Unlocked")
                .font(.system(size: 12, weight: .bold))
                .kerning(0.1 * 12)
        }
        .foregroundStyle(Color.wfGreenDeep)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial)
        .overlay(
            Capsule().stroke(Color.white.opacity(0.6), lineWidth: 0.5)
        )
        .clipShape(Capsule())
    }
}

/// Animated green check disc with halo + scale-in.
private struct AnimatedCheck: View {
    @State private var scale: CGFloat = 0.4
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.wfGreen.opacity(0.28), Color.wfGreen.opacity(0)],
                        center: .center,
                        startRadius: 30,
                        endRadius: 110
                    )
                )
                .frame(width: 200, height: 200)

            Circle()
                .fill(Color.wfGreen)
                .frame(width: 160, height: 160)
                .shadow(color: Color.wfGreen.opacity(0.5), radius: 20, x: 0, y: 12)
                .scaleEffect(scale)
                .opacity(opacity)

            Image(systemName: "checkmark")
                .font(.system(size: 80, weight: .heavy))
                .foregroundStyle(.white)
                .scaleEffect(scale)
                .opacity(opacity)
        }
        .frame(width: 200, height: 200)
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.6)) {
                scale = 1
                opacity = 1
            }
        }
    }
}

/// Curly-quoted italic motivational line.
private struct QuoteView: View {
    let text: String

    var body: some View {
        (
            Text("\u{201C}").foregroundStyle(Color.wfGreenDeep).font(.system(size: 18, weight: .bold)) +
            Text(" \(text) ").foregroundStyle(Color.wfInk2) +
            Text("\u{201D}").foregroundStyle(Color.wfGreenDeep).font(.system(size: 18, weight: .bold))
        )
        .font(.system(size: 14, weight: .medium))
        .italic()
        .multilineTextAlignment(.center)
        .lineSpacing(4)
    }
}

/// Burst of colored particles (simplified version of the design's 12-piece confetti).
private struct ConfettiLayer: View {
    private static let colors: [Color] = [
        Color.wfGreen, Color.wfBlue, Color.wfOrange,
        Color(hex: "FF2D55"), Color(hex: "AF52DE"), Color(hex: "FFCC00")
    ]

    var body: some View {
        ZStack {
            ForEach(0..<12, id: \.self) { i in
                ConfettiPiece(index: i, color: Self.colors[i % Self.colors.count])
            }
        }
    }
}

private struct ConfettiPiece: View {
    let index: Int
    let color: Color

    @State private var animate = false
    @State private var rotate = false

    private var startX: CGFloat {
        CGFloat([20, 75, 50, 25, 60, 80, 15, 88, 70, 35, 45, 12][index % 12]) / 100 * 360
    }
    private var endXOffset: CGFloat {
        CGFloat([30, -40, 20, -30, -50, 60, -25, -60, 35, -20, 25, -45][index % 12])
    }
    private var endYOffset: CGFloat {
        CGFloat([200, 220, 240, 180, 210, 230, 195, 215, 200, 185, 220, 205][index % 12])
    }

    var body: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(color)
            .frame(width: 8, height: 12)
            .rotationEffect(.degrees(rotate ? 720 : 0))
            .position(x: animate ? startX + endXOffset : startX,
                      y: animate ? 380 + endYOffset : 380)
            .opacity(animate ? 0 : 1)
            .onAppear {
                withAnimation(.easeOut(duration: 2.4).delay(Double(index) * 0.08)) {
                    animate = true
                }
                withAnimation(.linear(duration: 2.4).delay(Double(index) * 0.08)) {
                    rotate = true
                }
            }
    }
}

#Preview {
    MotivationView(
        viewModel: {
            let vm = RecordViewModel(
                repository: WeightRecordRepository(context: WeightFlowPreview.context)
            )
            vm.quote = MotivationService.selectQuote()
            return vm
        }(),
        onDone: {}
    )
}

import SwiftData

private enum PreviewHelper {
    @MainActor static let context: ModelContext = {
        try! ModelContainer(
            for: WeightRecord.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        ).mainContext
    }()
}