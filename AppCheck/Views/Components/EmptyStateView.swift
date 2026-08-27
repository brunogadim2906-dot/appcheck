import SwiftUI

/// Estado vazio: um ponto de luz respirando, título curto e uma única ação
/// acesa. É o momento em que a marca aparece inteira.
struct EmptyStateView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breathing = false

    let icon: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 40, weight: .ultraLight))
                .foregroundStyle(Theme.lime)
                .shadow(color: Theme.glowLarge, radius: 20)
                .scaleEffect(breathing ? 1.06 : 1)
                .opacity(breathing ? 1 : 0.85)
                .animation(
                    reduceMotion ? nil : .easeInOut(duration: 4.5).repeatForever(autoreverses: true),
                    value: breathing
                )

            Text(title)
                .font(AppFont.display(25))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)

            Text(message)
                .font(AppFont.ui(13.5, weight: .medium))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle.uppercased())
                        .font(AppFont.mono(11, weight: .medium))
                        .tracking(1.6)
                        .foregroundStyle(Theme.onLime)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(Theme.lime, in: Capsule())
                        .limeGlow(18, strong: true)
                }
                .buttonStyle(PressableStyle())
                .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 46)
        .onAppear { breathing = true }
    }
}

#Preview {
    EmptyStateView(
        icon: "checklist",
        title: "Nenhuma lista ainda",
        message: "Crie sua primeira checklist para começar.",
        actionTitle: "Nova lista",
        action: {}
    )
    .background(AuroraBackground())
}
