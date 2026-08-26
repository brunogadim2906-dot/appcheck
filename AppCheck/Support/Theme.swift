import SwiftUI

/// Identidade do AppCheck — direção **"marca-texto"**.
///
/// Tinta quase preta sobre papel frio, e o lime `#A7F176` usado como um
/// marcador de texto: bloco de cor que passa por cima do que importa, nunca
/// diluído em fundo de tela inteira. No tema escuro o papel vira noite e o
/// lime ganha permissão de ser texto — é a única cor que brilha ali.
enum Theme {

    // MARK: - Marcador

    /// O lime. É o mesmo nos dois temas: ele é a assinatura.
    static let lime = Color(hex: 0xA7F176)
    /// O que fica escrito **em cima** do lime.
    static let onLime = dynamic(light: 0x0F150D, dark: 0x0A0E08)
    /// Lime como texto/ícone. No claro escurece para passar em contraste;
    /// no escuro é o próprio lime.
    static let limeInk = dynamic(light: 0x2E6211, dark: 0xA7F176)
    /// Lavagem de lime para fundos de campo em foco.
    static let limeWash = dynamic(light: 0xE8FAD6, dark: 0xA7F176, darkAlpha: 0.13)

    // MARK: - Papel e tinta

    static let ground = dynamic(light: 0xF1F3EA, dark: 0x0A0E08)
    static let panel = dynamic(light: 0xFFFFFF, dark: 0x121A0F)
    static let panelAlt = dynamic(light: 0xE9ECE0, dark: 0x1A2416)
    static let ink = dynamic(light: 0x0F150D, dark: 0xF0F5EA)
    static let inkSoft = dynamic(light: 0x59634E, dark: 0x9FAC95)
    static let inkFaint = dynamic(light: 0x8B9581, dark: 0x6A7761)
    static let rule = dynamic(light: 0xDCE1D2, dark: 0x232E1E)
    static let hairline = dynamic(light: 0xC8D0BB, dark: 0x2E3B27)

    // MARK: - Semânticos

    static let danger = dynamic(light: 0xC3362A, dark: 0xFF7B69)
    static let dangerWash = dynamic(light: 0xFBE7E4, dark: 0xFF7B69, darkAlpha: 0.15)

    // MARK: - Forma e movimento

    static let corner: CGFloat = 22
    static let cornerControl: CGFloat = 14
    static let spacing: CGFloat = 14

    static let ease = Animation.timingCurve(0.2, 0.7, 0.3, 1, duration: 0.32)
    static let pop = Animation.spring(response: 0.36, dampingFraction: 0.55)

    // MARK: - Internos

    // Versões UIColor, para as barras do sistema (que só falam UIKit).
    static let uiGround = uiDynamic(light: 0xF1F3EA, dark: 0x0A0E08)
    static let uiInk = uiDynamic(light: 0x0F150D, dark: 0xF0F5EA)
    static let uiInkFaint = uiDynamic(light: 0x8B9581, dark: 0x6A7761)
    static let uiLimeInk = uiDynamic(light: 0x2E6211, dark: 0xA7F176)
    static let uiRule = uiDynamic(light: 0xDCE1D2, dark: 0x232E1E)

    static func uiDynamic(light: UInt32, dark: UInt32, darkAlpha: CGFloat = 1) -> UIColor {
        UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(hex: dark, alpha: darkAlpha)
                : UIColor(hex: light)
        }
    }

    private static func dynamic(light: UInt32, dark: UInt32, darkAlpha: Double = 1) -> Color {
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(hex: dark, alpha: darkAlpha)
                : UIColor(hex: light)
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

    var foreground: Color {
        switch self {
        case .late: return Theme.danger
        case .attention: return Theme.onLime
        case .done, .neutral, .none: return Theme.inkSoft
        }
    }

    var background: Color {
        switch self {
        case .late: return Theme.dangerWash
        case .attention: return Theme.lime
        case .done, .neutral, .none: return Theme.panelAlt
        }
    }
}
