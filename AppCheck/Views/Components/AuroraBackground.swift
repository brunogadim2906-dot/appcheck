import SwiftUI

/// O fundo do app: três luzes desfocadas que respiram atrás do vidro.
/// É o único lugar onde o lime cobre área grande — e mesmo assim, difuso.
struct AuroraBackground: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breathing = false

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height

            ZStack {
                Theme.ground

                orb(Theme.auroraPrimary, size: w * 1.15)
                    .position(x: w * 0.86, y: h * 0.06)

                orb(Theme.auroraSecondary, size: w * 1.3)
                    .position(x: w * 0.08, y: h * 0.86)

                orb(Theme.auroraTertiary, size: w * 1.5)
                    .position(x: w * 0.6, y: h * 0.52)
            }
            .scaleEffect(breathing ? 1.08 : 1)
            .animation(
                reduceMotion ? nil : .easeInOut(duration: 8).repeatForever(autoreverses: true),
                value: breathing
            )
        }
        .ignoresSafeArea()
        .onAppear { breathing = true }
    }

    private func orb(_ color: Color, size: CGFloat) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color, color.opacity(0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: size / 2
                )
            )
            .frame(width: size, height: size)
            .blur(radius: 40)
    }
}

#Preview {
    AuroraBackground()
}
