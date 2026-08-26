import Combine
import SwiftUI
import SwiftData
import UIKit
import UserNotifications

/// Lembretes rápidos. O topo é um compositor de uma linha: escreve o texto e
/// toca em um atalho — o lembrete já nasce agendado.
struct RemindersView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase

    @Query(sort: \Reminder.fireDate) private var reminders: [Reminder]

    @AppStorage("com.appcheck.lastPresetMinutes") private var lastPreset = 15

    @State private var draftTitle = ""
    @State private var editorTarget: ReminderEditorTarget?
    @State private var confirmation: String?
    @State private var confirmationTask: Task<Void, Never>?
    @State private var notificationsBlocked = false
    @State private var now = Date.now
    @FocusState private var titleFocused: Bool

    private let ticker = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    private let presets = [5, 10, 15, 30, 60]

    // MARK: - Agrupamentos

    private var pending: [Reminder] { reminders.filter { !$0.isCompleted } }

    private var overdue: [Reminder] { pending.filter { $0.fireDate < now } }

    private var today: [Reminder] {
        pending.filter { $0.fireDate >= now && Calendar.current.isDateInToday($0.fireDate) }
    }

    private var tomorrow: [Reminder] {
        pending.filter { $0.fireDate >= now && Calendar.current.isDateInTomorrow($0.fireDate) }
    }

    private var later: [Reminder] {
        pending.filter { reminder in
            let calendar = Calendar.current
            return reminder.fireDate >= now
                && !calendar.isDateInToday(reminder.fireDate)
                && !calendar.isDateInTomorrow(reminder.fireDate)
        }
    }

    private var completed: [Reminder] {
        reminders.filter(\.isCompleted)
            .sorted { ($0.completedAt ?? $0.fireDate) > ($1.completedAt ?? $1.fireDate) }
            .prefix(15)
            .map { $0 }
    }

    // MARK: - Corpo

    var body: some View {
        VStack(spacing: 0) {
            composer
            Divider()
            list
        }
        .navigationTitle("Lembretes")
        .navigationBarTitleDisplayMode(.large)
        .background(Color(uiColor: .systemGroupedBackground))
        .onReceive(ticker) { now = $0 }
        .task { await refreshPermission() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                now = .now
                Task { await refreshPermission() }
            }
        }
        .sheet(item: $editorTarget) { target in
            ReminderEditorView(target: target) { message in
                draftTitle = ""
                confirm(message)
            }
        }
    }

    // MARK: - Compositor

    private var composer: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "bell")
                    .foregroundStyle(Theme.inkSoft)

                TextField("Lembrar de…", text: $draftTitle)
                    .focused($titleFocused)
                    .submitLabel(.done)
                    .onSubmit { createQuick(minutes: lastPreset) }

                if !draftTitle.isEmpty {
                    Button {
                        draftTitle = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Theme.inkSoft)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Limpar")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background {
                RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                    .fill(Theme.panel)
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                            .strokeBorder(Theme.rule, lineWidth: 1)
                    }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(presets, id: \.self) { minutes in
                        QuickChip(
                            label: presetLabel(minutes),
                            isPreferred: minutes == lastPreset
                        ) {
                            createQuick(minutes: minutes)
                        }
                    }

                    QuickChip(label: "Data e hora", icon: "calendar") {
                        openDatePicker()
                    }
                }
                .padding(.horizontal, 2)
                .padding(.vertical, 2)
            }

            if let confirmation {
                Label(confirmation, systemImage: "checkmark.circle")
                    .font(.footnote)
                    .foregroundStyle(Theme.inkSoft)
                    .transition(.opacity)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(Color(uiColor: .systemBackground))
        .animation(.snappy, value: confirmation)
    }

    // MARK: - Lista

    private var list: some View {
        List {
            if notificationsBlocked {
                Section {
                    permissionBanner
                }
            }

            if reminders.isEmpty {
                Section {
                    EmptyStateView(
                        icon: "bell.badge",
                        title: "Nenhum lembrete",
                        message: "Escreva acima o que você quer lembrar e toque em um atalho. O aviso já sai agendado.",
                        actionTitle: "Escrever agora",
                        action: { titleFocused = true }
                    )
                    .listRowBackground(Color.clear)
                }
            }

            section("Atrasados", overdue)
            section("Hoje", today)
            section("Amanhã", tomorrow)
            section("Próximos", later)
            section("Concluídos", completed)
        }
        .listStyle(.insetGrouped)
        .paperList()
    }

    @ViewBuilder
    private func section(_ title: String, _ items: [Reminder]) -> some View {
        if !items.isEmpty {
            Section {
                ForEach(items) { reminder in
                    ReminderRow(
                        reminder: reminder,
                        now: now,
                        onToggle: { toggle(reminder) },
                        onEdit: { editorTarget = .existing(reminder) }
                    )
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            delete(reminder)
                        } label: {
                            Label("Excluir", systemImage: "trash")
                        }
                    }
                    .contextMenu {
                        Button {
                            editorTarget = .existing(reminder)
                        } label: {
                            Label("Editar", systemImage: "pencil")
                        }

                        if !reminder.isCompleted {
                            Menu {
                                ForEach(presets, id: \.self) { minutes in
                                    Button(presetLabel(minutes)) {
                                        snooze(reminder, minutes: minutes)
                                    }
                                }
                            } label: {
                                Label("Adiar", systemImage: "clock.arrow.circlepath")
                            }
                        }

                        Divider()

                        Button(role: .destructive) {
                            delete(reminder)
                        } label: {
                            Label("Excluir", systemImage: "trash")
                        }
                    }
                }
            } header: {
                SectionLabel(title)
            }
            .textCase(nil)
        }
    }

    private var permissionBanner: some View {
        HStack(alignment: .top, spacing: Theme.spacing) {
            Image(systemName: "bell.slash")
                .font(.title3)
                .foregroundStyle(Theme.ink)

            VStack(alignment: .leading, spacing: 4) {
                Text("Notificações desativadas")
                    .font(AppFont.ui(15, weight: .bold))
                Text("Os lembretes continuam salvos aqui, mas o app não consegue te avisar.")
                    .font(.footnote)
                    .foregroundStyle(Theme.inkSoft)
                Button("Abrir Ajustes") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        openURL(url)
                    }
                }
                .font(.footnote)
                .buttonStyle(.borderless)
                .padding(.top, 2)
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Ações

    private func presetLabel(_ minutes: Int) -> String {
        minutes == 60 ? "1 h" : "\(minutes) min"
    }

    private func createQuick(minutes: Int) {
        let title = draftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else {
            titleFocused = true
            return
        }

        let fireDate = Date.now.addingTimeInterval(TimeInterval(minutes * 60))
        let reminder = Reminder(
            title: title,
            fireDate: fireDate,
            leadMinutes: Reminder.suggestedLead(until: fireDate)
        )
        context.insert(reminder)

        lastPreset = minutes
        draftTitle = ""
        confirm("Lembrete às \(ReminderFormatter.time(fireDate)) · daqui a \(presetLabel(minutes))")
        activate(reminder.payload)
    }

    private func openDatePicker() {
        let title = draftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else {
            titleFocused = true
            return
        }
        editorTarget = .new(title: title)
    }

    private func toggle(_ reminder: Reminder) {
        withAnimation(.snappy) {
            reminder.markCompleted(!reminder.isCompleted)
        }
        if reminder.isCompleted {
            NotificationScheduler.shared.cancel(id: reminder.id)
        } else {
            activate(reminder.payload)
        }
    }

    private func snooze(_ reminder: Reminder, minutes: Int) {
        let fireDate = Date.now.addingTimeInterval(TimeInterval(minutes * 60))
        reminder.fireDate = fireDate
        reminder.leadMinutes = Reminder.suggestedLead(until: fireDate)
        reminder.markCompleted(false)
        confirm("Adiado para \(ReminderFormatter.time(fireDate))")
        activate(reminder.payload)
    }

    private func delete(_ reminder: Reminder) {
        let id = reminder.id
        context.delete(reminder)
        NotificationScheduler.shared.cancel(id: id)
    }

    /// Garante permissão e agenda. Se o usuário negou, mostra o aviso na lista.
    private func activate(_ payload: ReminderPayload) {
        Task {
            let granted = await NotificationScheduler.shared.requestAuthorizationIfNeeded()
            notificationsBlocked = !granted
            if granted {
                await NotificationScheduler.shared.schedule(payload)
            }
        }
    }

    private func refreshPermission() async {
        let status = await NotificationScheduler.shared.authorizationStatus()
        notificationsBlocked = (status == .denied) && !reminders.isEmpty
    }

    private func confirm(_ text: String) {
        confirmation = text
        confirmationTask?.cancel()
        confirmationTask = Task {
            try? await Task.sleep(for: .seconds(2.8))
            if !Task.isCancelled {
                confirmation = nil
            }
        }
    }
}

#Preview {
    NavigationStack {
        RemindersView()
    }
    .modelContainer(AppModelContainer.preview())
}
