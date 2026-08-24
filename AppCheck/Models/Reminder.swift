import Foundation
import SwiftData

/// Lembrete rápido: um título e um horário. Sem grupo, sem itens — a ideia é
/// criar em dois toques e esquecer que existe até o app avisar.
@Model
final class Reminder {
    var id: UUID = UUID()
    var title: String = ""
    var fireDate: Date = Date.now
    var createdAt: Date = Date.now
    var isCompleted: Bool = false
    var completedAt: Date?

    /// Minutos de antecedência do aviso prévio. 0 = sem aviso antes.
    var leadMinutes: Int = 0

    init(title: String, fireDate: Date, leadMinutes: Int = 0) {
        self.id = UUID()
        self.title = title
        self.fireDate = fireDate
        self.createdAt = .now
        self.isCompleted = false
        self.completedAt = nil
        self.leadMinutes = leadMinutes
    }
}

extension Reminder {
    var displayTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Sem título" : title
    }

    /// Cópia imutável usada para agendar notificações fora da thread do SwiftData.
    var payload: ReminderPayload {
        ReminderPayload(id: id, title: displayTitle, fireDate: fireDate, leadMinutes: leadMinutes)
    }

    func markCompleted(_ completed: Bool) {
        guard isCompleted != completed else { return }
        isCompleted = completed
        completedAt = completed ? .now : nil
    }

    func timing(now: Date = .now) -> ScheduleSummary {
        ReminderFormatter.timing(fireDate, isCompleted: isCompleted, now: now)
    }

    /// Antecedência que faz sentido para um lembrete que falta `date - now`.
    /// Evita "faltam 15 minutos" em lembrete de 5 minutos.
    static func suggestedLead(until date: Date, from now: Date = .now) -> Int {
        let minutes = Int(date.timeIntervalSince(now) / 60)
        switch minutes {
        case ..<16: return 0
        case ..<45: return 5
        default: return 15
        }
    }

    static let leadOptions = [0, 5, 10, 15, 30, 60]
}

/// Snapshot sem referência ao SwiftData, seguro para passar entre tarefas.
struct ReminderPayload: Sendable {
    let id: UUID
    let title: String
    let fireDate: Date
    let leadMinutes: Int
}

enum ReminderFormatter {

    /// "14:30"
    static func time(_ date: Date) -> String {
        timeFormatter.string(from: date)
    }

    /// "sáb, 30/08"
    static func weekdayDate(_ date: Date) -> String {
        weekdayFormatter.string(from: date)
    }

    /// Corpo do aviso prévio: "Faltam 15 minutos!", "Falta 1 hora!".
    static func leadBody(minutes: Int) -> String {
        switch minutes {
        case 60: return "Falta 1 hora!"
        case 1: return "Falta 1 minuto!"
        default: return "Faltam \(minutes) minutos!"
        }
    }

    /// Resumo do horário do lembrete, reaproveitando o badge das checklists.
    static func timing(_ date: Date, isCompleted: Bool, now: Date = .now) -> ScheduleSummary {
        if isCompleted {
            return ScheduleSummary(text: "Concluído", urgency: .done)
        }

        let calendar = Calendar.current
        let minutes = Int((date.timeIntervalSince(now) / 60).rounded())

        if minutes < 0 {
            return ScheduleSummary(text: "Atrasado · \(time(date))", urgency: .late)
        }
        if minutes < 1 {
            return ScheduleSummary(text: "Agora", urgency: .late)
        }
        if minutes < 60 {
            let unit = minutes == 1 ? "minuto" : "minutos"
            return ScheduleSummary(text: "Em \(minutes) \(unit)", urgency: .attention)
        }
        if calendar.isDateInToday(date) {
            return ScheduleSummary(text: "Hoje às \(time(date))", urgency: .attention)
        }
        if calendar.isDateInTomorrow(date) {
            return ScheduleSummary(text: "Amanhã às \(time(date))", urgency: .neutral)
        }

        let days = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: now),
            to: calendar.startOfDay(for: date)
        ).day ?? 0

        if days < 7 {
            return ScheduleSummary(text: "\(weekdayFormatter.string(from: date)) às \(time(date))", urgency: .neutral)
        }
        return ScheduleSummary(text: "\(ScheduleFormatter.shortDate(date)) às \(time(date))", urgency: .neutral)
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.setLocalizedDateFormatFromTemplate("Hm")
        return formatter
    }()

    private static let weekdayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.setLocalizedDateFormatFromTemplate("EEEddMM")
        return formatter
    }()
}
