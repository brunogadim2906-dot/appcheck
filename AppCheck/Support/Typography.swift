import SwiftUI

/// A escala tipográfica da identidade, em três vozes:
///
/// - **display** — grotesca pesada, bem apertada, nos títulos de tela e nos
///   números grandes. É o que segura a composição sem precisar de cor.
/// - **ui** — a sans do sistema no corpo e nas linhas de lista.
/// - **mono** — SF Mono em todo número, data e rótulo de seção. Dinheiro e
///   porcentagem alinhados em coluna, e rótulo com cara de etiqueta.
///
/// Na versão web as três vozes são Bricolage Grotesque / Manrope / DM Mono.
/// Trocar aqui por fontes empacotadas é um passo isolado quando quiser.
enum AppFont {
    static func display(_ size: CGFloat, weight: Font.Weight = .heavy) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    static func ui(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight)
    }
}

/// Rótulo de seção: mono, caixa alta, bem espaçado, com um fio até a borda.
struct SectionLabel: View {
    let text: String
    var trailing: AnyView?

    init(_ text: String) {
        self.text = text
        self.trailing = nil
    }

    init<T: View>(_ text: String, @ViewBuilder trailing: () -> T) {
        self.text = text
        self.trailing = AnyView(trailing())
    }

    var body: some View {
        HStack(spacing: 10) {
            Text(text.uppercased())
                .font(AppFont.mono(10.5, weight: .medium))
                .tracking(1.8)
                .foregroundStyle(Theme.inkSoft)

            Rectangle()
                .fill(Theme.rule)
                .frame(height: 1)

            if let trailing {
                trailing
            }
        }
        .padding(.vertical, 2)
    }
}

/// Feedback de toque: o controle encolhe enquanto está pressionado.
struct PressableStyle: ButtonStyle {
    var scale: CGFloat = 0.92

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension View {
    /// Apaga o fundo cinza da `List` e deixa a aurora aparecer, com as
    /// linhas em vidro fosco por cima.
    func glassList() -> some View {
        self
            .scrollContentBackground(.hidden)
            .listRowBackground(
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .overlay { Theme.panelAlt }
            )
            .listRowSeparatorTint(Theme.rule)
    }

    /// Número grande com a luz da marca por trás.
    func glowNumber(_ size: CGFloat = 34) -> some View {
        self
            .font(AppFont.display(size, weight: .heavy))
            .foregroundStyle(Theme.ink)
            .shadow(color: Theme.glowSmall, radius: 18)
    }

    /// Halo do lime em volta de um controle aceso.
    func limeGlow(_ radius: CGFloat = 14, strong: Bool = false) -> some View {
        self.shadow(color: strong ? Theme.glowLarge : Theme.glowSmall, radius: radius, y: 3)
    }
}
