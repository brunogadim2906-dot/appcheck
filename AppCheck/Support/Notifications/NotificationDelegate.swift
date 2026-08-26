import Foundation
import SwiftData
import UIKit
import UserNotifications

/// Mantém as notificações visíveis com o app aberto e trata as ações
/// "Adiar" e "Concluir" direto da notificação.
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let userInfo = response.notification.request.content.userInfo
        guard
            let raw = userInfo[NotificationScheduler.Ids.userInfoKey] as? String,
            let reminderID = UUID(uuidString: raw)
        else { return }

        let payload = await handle(action: response.actionIdentifier, reminderID: reminderID)
        if let payload {
            await NotificationScheduler.shared.schedule(payload)
        }
    }

    /// Aplica a ação no banco e devolve o payload quando precisa reagendar.
    @MainActor
    private func handle(action: String, reminderID: UUID) -> ReminderPayload? {
        let context = AppModelContainer.shared.mainContext
        let descriptor = FetchDescriptor<Reminder>(
            predicate: #Predicate<Reminder> { $0.id == reminderID }
        )
        guard let reminder = try? context.fetch(descriptor).first else { return nil }

        switch action {
        case NotificationScheduler.Ids.snooze:
            let minutes = NotificationScheduler.Ids.snoozeMinutes
            reminder.fireDate = Date.now.addingTimeInterval(TimeInterval(minutes * 60))
            reminder.leadMinutes = 0
            try? context.save()
            return reminder.payload

        case NotificationScheduler.Ids.complete:
            reminder.markCompleted(true)
            try? context.save()
            NotificationScheduler.shared.cancel(id: reminderID)
            return nil

        default:
            return nil
        }
    }
}

/// Só existe para plugar o delegate de notificações no ciclo de vida do app.
final class AppDelegate: NSObject, UIApplicationDelegate {
    private let notificationDelegate = NotificationDelegate()

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        Appearance.apply()
        UNUserNotificationCenter.current().delegate = notificationDelegate
        NotificationScheduler.shared.registerCategories()
        return true
    }
}
