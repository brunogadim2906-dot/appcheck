import SwiftUI

/// A escala tipográfica da identidade, em três vozes:
///
/// - **display** — serifa de alto contraste (New York) nos títulos de tela e
///   nos números grandes. É o que dá o tom editorial.
/// - **ui** — a sans do sistema no corpo e nas linhas de lista.
/// - **mono** — SF Mono em todo número, data e rótulo de seção. Dinheiro e
///   porcentagem alinhados em coluna, e rótulo com cara de etiqueta.
///
/// Na versão web as três vozes são Instrument Serif / Manrope / DM Mono.
/// Trocar aqui por fontes empacotadas é um passo isolado quando quiser.
enum AppFont {
    static func display(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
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

/// O marcador de texto: um bloco de lime levemente torto por trás do texto.
struct Highlighted: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundStyle(Theme.onLime)
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Theme.lime)
                    .rotationEffect(.degrees(-0.7))
            }
    }
}

extension View {
    /// Passa o marca-texto por cima.
    func highlighted() -> some View { modifier(Highlighted()) }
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
    /// Troca o fundo cinza padrão da `List` pelo papel da identidade e
    /// pinta as linhas com o painel da marca.
    func paperList() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background(Theme.ground)
            .listRowBackground(Theme.panel)
    }
}
