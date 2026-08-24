import SwiftUI

/// Barra de progresso linear, com legenda opcional de percentual e contagem.
struct ProgressBarView: View {
    let progress: Double
    var caption: String?
    var height: CGFloat = 8

    private var clamped: Double { min(max(progress, 0), 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Theme.ink.opacity(Theme.trackOpacity))
                    Capsule()
                        .fill(Theme.ink)
                        .frame(width: max(0, proxy.size.width * clamped))
                }
            }
            .frame(height: height)
            .animation(.snappy, value: clamped)

            if let caption {
                Text(caption)
                    .font(.footnote)
                    .foregroundStyle(Theme.inkSoft)
                    .monospacedDigit()
            }
        }
    }
}

#Preview {
    ProgressBarView(progress: 0.35, caption: "35% concluído · 3 de 8")
        .padding()
}
