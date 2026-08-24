import SwiftUI

struct ProgressBarView: View {
    let progress: Double
    var caption: String?
    var height: CGFloat = 10

    private var clamped: Double { min(max(progress, 0), 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.track)
                    Capsule()
                        .fill(Theme.brand)
                        .frame(width: max(0, proxy.size.width * clamped))
                }
            }
            .frame(height: height)
            .animation(Theme.ease, value: clamped)

            if let caption {
                Text(caption)
                    .font(.footnote)
                    .fontWeight(.medium)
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
