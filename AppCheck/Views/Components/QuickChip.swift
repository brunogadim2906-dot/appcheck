import SwiftUI

/// Atalho da criação rápida. Vidro quando dorme; aceso quando é o preferido.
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
                    .tracking(1)
            }
            .font(AppFont.mono(11, weight: .medium))
            .padding(.horizontal, 15)
            .padding(.vertical, 10)
            .foregroundStyle(isPreferred ? Theme.onLime : Theme.inkSoft)
            .background {
                Capsule()
                    .fill(isPreferred ? Theme.lime : Theme.panelAlt)
                    .overlay {
                        Capsule().strokeBorder(isPreferred ? Color.clear : Theme.glassLine, lineWidth: 1)
                    }
            }
            .shadow(color: isPreferred ? Theme.glowSmall : .clear, radius: 12, y: 3)
        }
        .buttonStyle(PressableStyle())
    }
}
