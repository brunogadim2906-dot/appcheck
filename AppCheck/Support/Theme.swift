import SwiftUI

/// Identidade visual (temporária) do AppCheck.
///
/// A marca é o lime `#A7F176`, usado como **superfície**: bloco de cor com
/// texto escuro em cima, nunca como cor de texto sobre fundo claro — onde o
/// acento precisa virar texto ou ícone, entra o verde profundo (`deep`).
/// Os neutros têm um leve viés verde para conversarem com a marca.
enum Theme {

    // MARK: - Marca

    /// Lime da marca. É o mesmo nos dois temas: ele é a assinatura.
    static let brand = Color(hex: 0xA7F176)
    /// Texto e ícones que ficam **em cima** do lime.
    static let onBrand = Color(hex: 0x12200B)
    /// Fundo suave da marca, para chips, badges e estados selecionados.
    static let brandSoft = dynamic(light: 0xEEFBE1, dark: 0xA7F176, darkAlpha: 0.15)
    /// Verde legível sobre fundo claro: botões de texto, ícones de ação, links.
    static let deep = dynamic(light: 0x3A7317, dark: 0xB6F58C)

    // MARK: - Neutros

    static let ink = dynamic(light: 0x131A11, dark: 0xF0F4EC)
    static let inkSoft = dynamic(light: 0x5E6B58, dark: 0x9AA894)
    static let inkFaint = dynamic(light: 0x8F9C89, dark: 0x69765F)
    static let ground = dynamic(light: 0xF4F6F1, dark: 0x0C110A)
    static let card = dynamic(light: 0xFFFFFF, dark: 0x161C13)
    static let surface = dynamic(light: 0xEEF1E9, dark: 0x1E251B)
    static let track = dynamic(light: 0xE1E6D9, dark: 0x2A331F)
    static let hairline = dynamic(light: 0xE4E8DD, dark: 0x242C20)

    // MARK: - Semânticos

    static let danger = dynamic(light: 0xCE3B2E, dark: 0xFF7264)
    static let dangerSoft = dynamic(light: 0xFDEBE8, dark: 0xFF7264, darkAlpha: 0.16)

    // MARK: - Forma e movimento

    static let corner: CGFloat = 20
    static let cornerControl: CGFloat = 14
    static let spacing: CGFloat = 13

    /// Curva padrão das transições de estado.
    static let ease = Animation.easeOut(duration: 0.28)
    /// Curva com leve overshoot, para o "pop" de marcar um item.
    static let pop = Animation.spring(response: 0.34, dampingFraction: 0.58)

    // MARK: - Internos

    private static func dynamic(light: UInt32, dark: UInt32, darkAlpha: Double = 1) -> Color {
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(hex: dark, alpha: darkAlpha)
                : UIColor(hex: light)
        })
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(uiColor: UIColor(hex: hex))
    }
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}

extension ScheduleUrgency {
    var iconName: String {
        switch self {
        case .late: return "exclamationmark.circle.fill"
        case .attention: return "clock.fill"
        case .done: return "checkmark.circle.fill"
        case .neutral, .none: return "calendar"
        }
    }

    /// Cor do texto e do ícone do badge.
    var foreground: Color {
        switch self {
        case .late: return Theme.danger
        case .attention: return Theme.deep
        case .done, .neutral, .none: return Theme.inkSoft
        }
    }

    /// Fundo do badge.
    var background: Color {
        switch self {
        case .late: return Theme.dangerSoft
        case .attention: return Theme.brandSoft
        case .done, .neutral, .none: return Theme.surface
        }
    }

    var isEmphasized: Bool { self == .late }
}
