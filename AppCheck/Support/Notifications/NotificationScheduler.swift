import Foundation
import UserNotifications

/// Agenda as notificações locais de cada lembrete.
///
/// Cada lembrete pode gerar até três avisos:
/// - `main`: no horário marcado — "É agora!"
/// - `lead`: X minutos antes — "Faltam 15 minutos!"
/// - `day`:  às 8h do dia, quando o lembrete é para outro dia — "É hoje às 14:30"
final class NotificationScheduler {
    static let shared = NotificationScheduler()
    private init() {}

    enum Ids {
        static let category = "REMINDER_CATEGORY"
        static let snooze = "REMINDER_SNOOZE"
        static let complete = "REMINDER_COMPLETE"
        static let userInfoKey = "reminderID"
        static let snoozeMinutes = 10
    }

    private var center: UNUserNotificationCenter { .current() }

    // MARK: - Configuração

    /// Ações que aparecem ao segurar a notificação.
    func registerCategories() {
        let snooze = UNNotificationAction(
            identifier: Ids.snooze,
            title: "Adiar \(Ids.snoozeMinutes) min",
            options: []
        )
        let complete = UNNotificationAction(
            identifier: Ids.complete,
            title: "Concluir",
            options: []
        )
        let category = UNNotificationCategory(
            identifier: Ids.category,
            actions: [snooze, complete],
            intentIdentifiers: [],
            options: []
        )
        center.setNotificationCategories([category])
    }

    // MARK: - Permissão

    func authorizationStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    /// Pede permissão só quando ainda não foi decidida. Retorna se pode notificar.
    @discardableResult
    func requestAuthorizationIfNeeded() async -> Bool {
        switch await authorizationStatus() {
        case .notDetermined:
            let granted = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted ?? false
        case .denied:
            return false
        default:
            return true
        }
    }

    // MARK: - Agendamento

    func schedule(_ payload: ReminderPayload) async {
        cancel(id: payload.id)

        let now = Date.now
        guard payload.fireDate > now else { return }

        let calendar = Calendar.current
        let clock = ReminderFormatter.time(payload.fireDate)

        await add(
            identifier: identifier(payload.id, kind: "main"),
            date: payload.fireDate,
            title: payload.title,
            body: "É agora! (\(clock))",
            reminderID: payload.id
        )

        if payload.leadMinutes > 0,
           let leadDate = calendar.date(byAdding: .minute, value: -payload.leadMinutes, to: payload.fireDate),
           leadDate > now {
            await add(
                identifier: identifier(payload.id, kind: "lead"),
                date: leadDate,
                title: payload.title,
                body: ReminderFormatter.leadBody(minutes: payload.leadMinutes),
                reminderID: payload.id
            )
        }

        // Aviso da manhã só para lembretes de outro dia, e só se sobrar
        // pelo menos meia hora entre as 8h e o horário marcado.
        if !calendar.isDate(payload.fireDate, inSameDayAs: now),
           let morning = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: payload.fireDate),
           morning > now,
           payload.fireDate.timeIntervalSince(morning) > 30 * 60 {
            await add(
                identifier: identifier(payload.id, kind: "day"),
                date: morning,
                title: payload.title,
                body: "É hoje às \(clock)",
                reminderID: payload.id
            )
        }
    }

    func cancel(id: UUID) {
        center.removePendingNotificationRequests(withIdentifiers: identifiers(for: id))
    }

    /// Reagenda tudo que está pendente — usado na abertura do app.
    func syncAll(_ payloads: [ReminderPayload]) async {
        for payload in payloads {
            await schedule(payload)
        }
    }

    // MARK: - Internos

    private func identifier(_ id: UUID, kind: String) -> String {
        "\(id.uuidString)-\(kind)"
    }

    private func identifiers(for id: UUID) -> [String] {
        ["main", "lead", "day"].map { identifier(id, kind: $0) }
    }

    private func add(identifier: String, date: Date, title: String, body: String, reminderID: UUID) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = Ids.category
        content.userInfo = [Ids.userInfoKey: reminderID.uuidString]

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute, .second],
            from: date
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        try? await center.add(request)
    }
}
