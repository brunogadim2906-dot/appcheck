import SwiftUI
import SwiftData
import UserNotifications

struct RootView: View {
    @Environment(\.modelContext) private var context

    var body: some View {
        ZStack {
            AuroraBackground()

            TabView {
                NavigationStack {
                    HomeView()
                }
                .tabItem {
                    Label("Listas", systemImage: "checklist")
                }

                NavigationStack {
                    RemindersView()
                }
                .tabItem {
                    Label("Lembretes", systemImage: "bell")
                }

                NavigationStack {
                    ExpenseGroupsView()
                }
                .tabItem {
                    Label("Gastos", systemImage: "dollarsign.circle")
                }
            }
            .tint(Theme.limeInk)
        }
        .task {
            SampleData.seedIfNeeded(in: context)
            await rescheduleReminders()
        }
    }

    /// Reagenda o que está pendente na abertura do app. Cobre os casos em que o
    /// sistema perdeu os agendamentos (reinstalação, restauração de backup) ou
    /// em que a permissão só foi concedida depois.
    private func rescheduleReminders() async {
        let status = await NotificationScheduler.shared.authorizationStatus()
        guard status != .denied, status != .notDetermined else { return }

        let pending = ((try? context.fetch(FetchDescriptor<Reminder>())) ?? [])
            .filter { !$0.isCompleted && $0.fireDate > .now }
            .map(\.payload)

        guard !pending.isEmpty else { return }
        await NotificationScheduler.shared.syncAll(pending)
    }
}

#Preview {
    RootView()
        .modelContainer(AppModelContainer.preview())
}
