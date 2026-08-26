import SwiftUI

/// Estado vazio com voz editorial: título em serifa grande, apoio curto,
/// e um único botão em bloco de lime.
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 40, weight: .ultraLight))
                .foregroundStyle(Theme.lime)

            Text(title)
                .font(AppFont.display(27))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)

            Text(message)
                .font(AppFont.ui(13.5, weight: .medium))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
                .lineSpacing(2)

            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle.uppercased())
                        .font(AppFont.mono(11.5, weight: .medium))
                        .tracking(1.4)
                        .foregroundStyle(Theme.onLime)
                        .padding(.horizontal, 26)
                        .padding(.vertical, 13)
                        .background(Theme.lime, in: Capsule())
                }
                .buttonStyle(PressableStyle())
                .padding(.top, 6)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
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
}
