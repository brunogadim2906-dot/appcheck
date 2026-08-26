import SwiftUI

/// Barra de progresso desenhada como uma passada de marca-texto: levemente
/// torta, cantos irregulares, sem parecer um componente de sistema.
struct ProgressBarView: View {
    let progress: Double
    var caption: String?
    var height: CGFloat = 14

    private var clamped: Double { min(max(progress, 0), 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(Theme.panelAlt)
                    UnevenRoundedRectangle(
                        topLeadingRadius: 2, bottomLeadingRadius: 5,
                        bottomTrailingRadius: 4, topTrailingRadius: 6,
                        style: .continuous
                    )
                    .fill(Theme.lime)
                    .frame(width: max(0, proxy.size.width * clamped))
                }
            }
            .frame(height: height)
            .rotationEffect(.degrees(-0.5))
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
        .padding()
}
