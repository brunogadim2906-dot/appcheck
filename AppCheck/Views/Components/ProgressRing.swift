import SwiftUI

/// Anel de progresso: trilho neutro, arco de luz.
struct ProgressRing: View {
    let progress: Double
    var size: CGFloat = 44
    var lineWidth: CGFloat = 3.5
    var showsLabel: Bool = true

    private var clamped: Double { min(max(progress, 0), 1) }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.rule, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: clamped)
                .stroke(Theme.lime, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: Theme.glowSmall, radius: 6)
            if showsLabel {
                Text("\(Int((clamped * 100).rounded()))")
                    .font(AppFont.mono(size * 0.26, weight: .medium))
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
    .padding(40)
    .background(AuroraBackground())
}
