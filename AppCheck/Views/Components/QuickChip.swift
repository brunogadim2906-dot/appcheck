import SwiftUI

/// Botão-atalho da criação rápida. Preenchido de lime quando é o atalho
/// preferido (o último usado, que também responde ao "return").
struct QuickChip: View {
    let label: String
    var icon: String?
    var isPreferred: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon {
                    Image(systemName: icon).imageScale(.small)
                }
                Text(label)
            }
            .font(.subheadline)
            .fontWeight(isPreferred ? .bold : .semibold)
            .padding(.horizontal, 15)
            .padding(.vertical, 9)
            .foregroundStyle(isPreferred ? Theme.onBrand : Theme.ink)
            .background(isPreferred ? Theme.brand : Theme.surface, in: Capsule())
        }
        .buttonStyle(PressableStyle())
    }
}

/// Feedback de toque: o controle encolhe um pouco enquanto está pressionado.
struct PressableStyle: ButtonStyle {
    var scale: CGFloat = 0.93

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}
