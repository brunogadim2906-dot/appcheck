import SwiftUI
import SwiftData

enum ReminderEditorTarget: Identifiable {
    case new(title: String)
    case existing(Reminder)

    var id: String {
        switch self {
        case .new(let title): return "new-reminder-\(title)"
        case .existing(let reminder): return "edit-reminder-\(reminder.id.uuidString)"
        }
    }

    var isNew: Bool {
        if case .new = self { return true }
        return false
    }
}

/// Criação com data/hora escolhida e edição de lembrete.
struct ReminderEditorView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let target: ReminderEditorTarget
    var onSaved: (String) -> Void = { _ in }

    @State private var title = ""
    @State private var fireDate = Date.now
    @State private var leadMinutes = 15
    @State private var isCompleted = false
    @State private var didLoad = false

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isPast: Bool { fireDate <= .now }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Lembrar de…", text: $title, axis: .vertical)
                        .lineLimit(1...3)
                }

                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(shortcuts, id: \.label) { shortcut in
                                QuickChip(label: shortcut.label) {
                                    fireDate = shortcut.date
                                    leadMinutes = Reminder.suggestedLead(until: shortcut.date)
                                }
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))

                    DatePicker(
                        "Quando",
                        selection: $fireDate,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .datePickerStyle(.compact)

                    Picker("Avisar antes", selection: $leadMinutes) {
                        ForEach(Reminder.leadOptions, id: \.self) { minutes in
                            Text(leadLabel(minutes)).tag(minutes)
                        }
                    }
                } header: {
                    Text("Quando avisar")
                } footer: {
                    Text(notificationSummary)
                }

                if !target.isNew {
                    Section {
                        Toggle("Concluído", isOn: $isCompleted)
                        Button("Excluir lembrete", role: .destructive, action: deleteReminder)
                    }
                }
            }
            .navigationTitle(target.isNew ? "Novo lembrete" : "Editar lembrete")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar", action: save)
                        .fontWeight(.semibold)
                        .disabled(trimmedTitle.isEmpty)
                }
            }
            .onAppear(perform: load)
        }
        .tint(Theme.limeInk)
    }

    // MARK: - Atalhos de horário

    private struct Shortcut {
        let label: String
        let date: Date
    }

    private var shortcuts: [Shortcut] {
        let calendar = Calendar.current
        let now = Date.now
        var result: [Shortcut] = [
            Shortcut(label: "Em 1 hora", date: now.addingTimeInterval(3600))
        ]

        if let evening = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: now), evening > now {
            result.append(Shortcut(label: "Hoje 18:00", date: evening))
        }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: now),
           let morning = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: tomorrow) {
            result.append(Shortcut(label: "Amanhã 09:00", date: morning))
        }
        if let nextWeek = calendar.date(byAdding: .day, value: 7, to: now),
           let morning = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: nextWeek) {
            result.append(Shortcut(label: "Em 1 semana", date: morning))
        }
        return result
    }

    private func leadLabel(_ minutes: Int) -> String {
        switch minutes {
        case 0: return "Não avisar antes"
        case 60: return "1 hora antes"
        default: return "\(minutes) min antes"
        }
    }

    /// Diz em texto quais notificações vão ser criadas — sem surpresa depois.
    private var notificationSummary: String {
        if isCompleted { return "Lembrete concluído: nenhum aviso será enviado." }
        if isPast { return "Esse horário já passou. O lembrete fica salvo, mas não vai notificar." }

        var parts = ["no horário (\(ReminderFormatter.time(fireDate)))"]
        if leadMinutes > 0 {
            parts.insert(leadLabel(leadMinutes).lowercased(), at: 0)
        }

        let calendar = Calendar.current
        if !calendar.isDateInToday(fireDate),
           let morning = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: fireDate),
           morning > .now,
           fireDate.timeIntervalSince(morning) > 30 * 60 {
            parts.append("e às 8h do dia, avisando \"É hoje às \(ReminderFormatter.time(fireDate))\"")
        }

        return "Você recebe: " + parts.joined(separator: ", ") + "."
    }

    // MARK: - Ações

    private func load() {
        guard !didLoad else { return }
        didLoad = true

        switch target {
        case .new(let draft):
            title = draft
            let suggestion = Date.now.addingTimeInterval(3600)
            fireDate = suggestion
            leadMinutes = Reminder.suggestedLead(until: suggestion)
        case .existing(let reminder):
            title = reminder.title
            fireDate = reminder.fireDate
            leadMinutes = reminder.leadMinutes
            isCompleted = reminder.isCompleted
        }
    }

    private func save() {
        guard !trimmedTitle.isEmpty else { return }

        let reminder: Reminder
        switch target {
        case .new:
            reminder = Reminder(title: trimmedTitle, fireDate: fireDate, leadMinutes: leadMinutes)
            context.insert(reminder)
        case .existing(let existing):
            existing.title = trimmedTitle
            existing.fireDate = fireDate
            existing.leadMinutes = leadMinutes
            existing.markCompleted(isCompleted)
            reminder = existing
        }

        let payload = reminder.payload
        let completed = reminder.isCompleted

        Task {
            if completed {
                NotificationScheduler.shared.cancel(id: payload.id)
            } else {
                let granted = await NotificationScheduler.shared.requestAuthorizationIfNeeded()
                if granted {
                    await NotificationScheduler.shared.schedule(payload)
                }
            }
        }

        onSaved(confirmationMessage)
        dismiss()
    }

    private var confirmationMessage: String {
        if isCompleted { return "Lembrete marcado como concluído" }
        if isPast { return "Salvo sem aviso (horário já passou)" }
        let calendar = Calendar.current
        if calendar.isDateInToday(fireDate) {
            return "Lembrete hoje às \(ReminderFormatter.time(fireDate))"
        }
        if calendar.isDateInTomorrow(fireDate) {
            return "Lembrete amanhã às \(ReminderFormatter.time(fireDate))"
        }
        return "Lembrete em \(ScheduleFormatter.shortDate(fireDate)) às \(ReminderFormatter.time(fireDate))"
    }

    private func deleteReminder() {
        guard case .existing(let reminder) = target else { return }
        let id = reminder.id
        context.delete(reminder)
        NotificationScheduler.shared.cancel(id: id)
        dismiss()
    }
}
