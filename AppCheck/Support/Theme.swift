import SwiftUI

/// Identidade do AppCheck — direção **"sala escura"**.
///
/// Vidro fosco flutuando sobre uma aurora. O lime `#A7F176` não pinta
/// superfície nenhuma: ele é **luz**. Vaza por trás do vidro no fundo e
/// acende só o que é acionável — botão principal, ícone de ação, item
/// marcado, progresso, foco. Todo o resto da interface é neutro.
enum Theme {

    // MARK: - A luz

    /// O lime. Só aparece como luz: preenchimento de ação, brilho, foco.
    static let lime = Color(hex: 0xA7F176)
    /// O que se escreve em cima do lime aceso.
    static let onLime = Color(hex: 0x0A1206)
    /// Lime como texto/ícone. Escurece no claro para passar em contraste.
    static let limeInk = dynamic(light: 0x356B14, dark: 0xA7F176)
    /// Véu de lime: fundo de estado ativo, campo em foco, aba selecionada.
    static let limeWash = dynamic(light: 0xA7F176, lightAlpha: 0.16, dark: 0xA7F176, darkAlpha: 0.12)
    /// Fio de lime que contorna o que está aceso.
    static let limeLine = dynamic(light: 0x78BE46, lightAlpha: 0.4, dark: 0xA7F176, darkAlpha: 0.3)

    // MARK: - Vidro e neutros

    /// Fundo da sala, atrás da aurora.
    static let ground = dynamic(light: 0xF2F3F0, dark: 0x070907)
    /// Superfície de vidro (cor de apoio; o desfoque real vem do `Material`).
    static let panel = dynamic(light: 0xFFFFFF, lightAlpha: 0.72, dark: 0xFFFFFF, darkAlpha: 0.048)
    /// Vidro mais discreto: estado pressionado, chips, avatares.
    static let panelAlt = dynamic(light: 0xFFFFFF, lightAlpha: 0.52, dark: 0xFFFFFF, darkAlpha: 0.028)
    /// Fio que dá a borda do vidro.
    static let glassLine = dynamic(light: 0x0C120C, lightAlpha: 0.07, dark: 0xFFFFFF, darkAlpha: 0.09)

    static let ink = dynamic(light: 0x0D110C, dark: 0xECEFEA)
    static let inkSoft = dynamic(light: 0x5A625A, dark: 0x959D93)
    static let inkFaint = dynamic(light: 0x8C948B, dark: 0x5F665D)
    static let rule = dynamic(light: 0x0C120C, lightAlpha: 0.08, dark: 0xFFFFFF, darkAlpha: 0.07)
    static let hairline = rule

    // MARK: - Semânticos

    static let danger = dynamic(light: 0xBE3225, dark: 0xFF7B69)
    static let dangerWash = dynamic(light: 0xBE3225, lightAlpha: 0.1, dark: 0xFF7B69, darkAlpha: 0.12)

    // MARK: - Aurora

    /// As três luzes do fundo, na ordem em que entram na composição.
    static let auroraPrimary = dynamic(light: 0xA7F176, lightAlpha: 0.46, dark: 0xA7F176, darkAlpha: 0.22)
    static let auroraSecondary = dynamic(light: 0x74D0B0, lightAlpha: 0.30, dark: 0x74D0B0, darkAlpha: 0.13)
    static let auroraTertiary = dynamic(light: 0xA7F176, lightAlpha: 0.16, dark: 0xA7F176, darkAlpha: 0.07)

    // MARK: - Forma e movimento

    static let corner: CGFloat = 24
    static let cornerControl: CGFloat = 16
    static let spacing: CGFloat = 14

    static let ease = Animation.timingCurve(0.22, 0.68, 0.28, 1, duration: 0.36)
    static let pop = Animation.spring(response: 0.38, dampingFraction: 0.55)

    // MARK: - Brilho

    /// Halo curto, para controles pequenos acesos.
    static let glowSmall = Color(hex: 0xA7F176).opacity(0.45)
    /// Halo largo, para o botão principal de uma tela.
    static let glowLarge = Color(hex: 0xA7F176).opacity(0.55)

    // MARK: - Internos

    static let uiGround = uiDynamic(light: 0xF2F3F0, dark: 0x070907)
    static let uiInk = uiDynamic(light: 0x0D110C, dark: 0xECEFEA)
    static let uiInkFaint = uiDynamic(light: 0x8C948B, dark: 0x5F665D)
    static let uiLimeInk = uiDynamic(light: 0x356B14, dark: 0xA7F176)

    static func uiDynamic(light: UInt32, dark: UInt32, darkAlpha: CGFloat = 1) -> UIColor {
        UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(hex: dark, alpha: darkAlpha)
                : UIColor(hex: light)
        }
    }

    private static func dynamic(
        light: UInt32, lightAlpha: Double = 1,
        dark: UInt32, darkAlpha: Double = 1
    ) -> Color {
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(hex: dark, alpha: darkAlpha)
                : UIColor(hex: light, alpha: lightAlpha)
        })
    }
}

extension Color {
    init(hex: UInt32) { self.init(uiColor: UIColor(hex: hex)) }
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

    /// O texto da etiqueta é sempre neutro — quem sinaliza é o ícone.
    var foreground: Color {
        switch self {
        case .late: return Theme.danger
        case .attention, .done, .neutral, .none: return Theme.inkSoft
        }
    }

    /// Só o que está chegando e o que atrasou ganham fundo.
    var background: Color {
        switch self {
        case .late: return Theme.dangerWash
        case .attention: return Theme.limeWash
        case .done, .neutral, .none: return Theme.panelAlt
        }
    }

    var border: Color {
        switch self {
        case .late: return .clear
        case .attention: return Theme.limeLine
        case .done, .neutral, .none: return Theme.rule
        }
    }

    /// O ícone acende só quando o prazo está chegando.
    var iconColor: Color {
        switch self {
        case .late: return Theme.danger
        case .attention: return Theme.limeInk
        case .done, .neutral, .none: return Theme.inkFaint
        }
    }
}
