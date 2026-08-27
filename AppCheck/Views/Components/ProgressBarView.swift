import SwiftUI

/// Barra fina: um filete de luz sobre trilho neutro.
struct ProgressBarView: View {
    let progress: Double
    var caption: String?
    var height: CGFloat = 6

    private var clamped: Double { min(max(progress, 0), 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.rule)
                    Capsule()
                        .fill(Theme.lime)
                        .frame(width: max(0, proxy.size.width * clamped))
                        .shadow(color: Theme.glowLarge, radius: 8)
                }
            }
            .frame(height: height)
            .animation(Theme.ease, value: clamped)

            if let caption {
                Text(caption)
                    .font(AppFont.mono(11))
                    .foregroundStyle(Theme.inkSoft)
            }
        }
    }
}

#Preview {
    ProgressBarView(progress: 0.35, caption: "35% concluído · 3 de 8")
        .padding(30)
        .background(AuroraBackground())
}
