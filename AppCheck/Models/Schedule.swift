import Foundation

/// Nível de destaque de um prazo. Como a identidade visual é monocromática,
/// a urgência vira peso/preenchimento no badge, não cor.
enum ScheduleUrgency {
    case none
    case neutral
    case attention
    case late
    case done
}

struct ScheduleSummary {
    let text: String
    let urgency: ScheduleUrgency

    var isEmpty: Bool { urgency == .none || text.isEmpty }

    static let empty = ScheduleSummary(text: "", urgency: .none)
}

/// Entidades que aceitam data inicial e/ou prazo final.
protocol Scheduled {
    var startDate: Date? { get set }
    var dueDate: Date? { get set }
}

enum ScheduleFormatter {

    /// Resumo curto do prazo, pronto para virar badge.
    static func summary(start: Date?, due: Date?, isCompleted: Bool, reference: Date = .now) -> ScheduleSummary {
        guard start != nil || due != nil else { return .empty }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: reference)

        if isCompleted {
            if let due {
                return ScheduleSummary(text: "Concluído · prazo \(shortDate(due))", urgency: .done)
            }
            return ScheduleSummary(text: "Concluído", urgency: .done)
        }

        if let due {
            let dueDay = calendar.startOfDay(for: due)
            let days = calendar.dateComponents([.day], from: today, to: dueDay).day ?? 0

            if days < 0 {
                let late = -days
                let unit = late == 1 ? "dia" : "dias"
                return ScheduleSummary(text: "Atrasado \(late) \(unit) · \(shortDate(due))", urgency: .late)
            }
            if days == 0 { return ScheduleSummary(text: "Vence hoje", urgency: .attention) }
            if days == 1 { return ScheduleSummary(text: "Vence amanhã", urgency: .attention) }
            if days <= 7 { return ScheduleSummary(text: "Vence em \(days) dias", urgency: .attention) }

            if let start, calendar.startOfDay(for: start) > today {
                return ScheduleSummary(text: "\(shortDate(start)) → \(shortDate(due))", urgency: .neutral)
            }
            return ScheduleSummary(text: "Até \(shortDate(due))", urgency: .neutral)
        }

        if let start {
            let startDay = calendar.startOfDay(for: start)
            if startDay > today { return ScheduleSummary(text: "Começa \(shortDate(start))", urgency: .neutral) }
            return ScheduleSummary(text: "Desde \(shortDate(start))", urgency: .neutral)
        }

        return .empty
    }

    /// "12/03" quando o ano é o atual, "12/03/2027" caso contrário.
    static func shortDate(_ date: Date, reference: Date = .now) -> String {
        let calendar = Calendar.current
        if calendar.component(.year, from: date) == calendar.component(.year, from: reference) {
            return dayMonthFormatter.string(from: date)
        }
        return fullDateFormatter.string(from: date)
    }

    static func longDate(_ date: Date) -> String {
        longDateFormatter.string(from: date)
    }

    private static let dayMonthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.setLocalizedDateFormatFromTemplate("ddMM")
        return formatter
    }()

    private static let fullDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }()

    private static let longDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}
