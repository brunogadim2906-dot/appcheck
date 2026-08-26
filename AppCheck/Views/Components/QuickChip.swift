import SwiftUI

/// Atalho da criação rápida. Contorno fino quando dorme, bloco de lime
/// quando é o atalho preferido.
struct QuickChip: View {
    let label: String
    var icon: String?
    var isPreferred: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon {
                    Image(systemName: icon).font(.system(size: 11, weight: .semibold))
                }
                Text(label.uppercased())
                    .tracking(0.9)
            }
            .font(AppFont.mono(11.5, weight: .medium))
            .padding(.horizontal, 15)
            .padding(.vertical, 10)
            .foregroundStyle(isPreferred ? Theme.onLime : Theme.ink)
            .background {
                Capsule()
                    .fill(isPreferred ? Theme.lime : Color.clear)
                    .overlay {
                        Capsule().strokeBorder(isPreferred ? Color.clear : Theme.rule, lineWidth: 1)
                    }
            }
        }
        .buttonStyle(PressableStyle())
    }
}
