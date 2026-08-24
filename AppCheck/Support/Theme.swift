import SwiftUI

/// Tokens visuais do app. Enquanto não existe identidade visual, tudo é
/// monocromático: só tons semânticos do sistema (preto/branco/cinza),
/// que já se adaptam a light e dark mode.
enum Theme {
    static let corner: CGFloat = 14
    static let badgeCorner: CGFloat = 8
    static let spacing: CGFloat = 12

    static let ink = Color.primary
    static let inkSoft = Color.secondary
    static let surface = Color(uiColor: .secondarySystemBackground)
    static let hairline = Color(uiColor: .separator)

    static let trackOpacity: Double = 0.15
}

extension ScheduleUrgency {
    var iconName: String {
        switch self {
        case .late: return "exclamationmark.circle"
        case .attention: return "clock"
        case .done: return "checkmark.circle"
        case .neutral: return "calendar"
        case .none: return "calendar"
        }
    }

    var isEmphasized: Bool { self == .late }
}
