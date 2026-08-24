import SwiftUI

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 11) {
            Image(systemName: icon)
                .font(.system(size: 42, weight: .light))
                .foregroundStyle(Theme.brand)
            Text(title)
                .font(.headline)
                .fontWeight(.bold)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundStyle(Theme.onBrand)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 11)
                        .background(Theme.brand, in: Capsule())
                }
                .buttonStyle(PressableStyle())
                .padding(.top, 6)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 34)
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
