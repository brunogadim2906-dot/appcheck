import SwiftUI

/// Anel de progresso com o percentual no centro. O arco é lime da marca.
struct ProgressRing: View {
    let progress: Double
    var size: CGFloat = 42
    var lineWidth: CGFloat = 3.5
    var showsLabel: Bool = true

    private var clamped: Double { min(max(progress, 0), 1) }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: clamped)
                .stroke(Theme.brand, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            if showsLabel {
                Text("\(Int((clamped * 100).rounded()))")
                    .font(.system(size: size * 0.3, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
            }
        }
        .frame(width: size, height: size)
        .animation(Theme.ease, value: clamped)
        .accessibilityLabel("Progresso")
        .accessibilityValue("\(Int((clamped * 100).rounded())) por cento")
    }
}

#Preview {
    HStack(spacing: 16) {
        ProgressRing(progress: 0)
        ProgressRing(progress: 0.4)
        ProgressRing(progress: 1)
    }
    .padding()
}
