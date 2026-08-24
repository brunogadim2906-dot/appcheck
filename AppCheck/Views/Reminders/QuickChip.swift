import SwiftUI

/// Botão-atalho da criação rápida. Preenchido quando é o atalho preferido
/// (o último usado, que também responde ao "return" do teclado).
struct QuickChip: View {
    let label: String
    var icon: String?
    var isPreferred: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let icon {
                    Image(systemName: icon).imageScale(.small)
                }
                Text(label)
            }
            .font(.subheadline)
            .fontWeight(isPreferred ? .semibold : .regular)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .foregroundStyle(isPreferred ? Color(uiColor: .systemBackground) : Theme.ink)
            .background {
                Capsule().fill(isPreferred ? Theme.ink : Color.clear)
            }
            .overlay {
                Capsule().strokeBorder(
                    isPreferred ? Color.clear : Theme.ink.opacity(0.25),
                    lineWidth: 1
                )
            }
        }
        .buttonStyle(.plain)
    }
}
