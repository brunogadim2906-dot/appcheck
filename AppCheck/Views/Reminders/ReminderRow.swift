import SwiftUI

struct ReminderRow: View {
    let reminder: Reminder
    let now: Date
    let onToggle: () -> Void
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Theme.spacing) {
            Button(action: onToggle) {
                CheckMark(isOn: reminder.isCompleted, shape: .circle, size: 24)
            }
            .buttonStyle(PressableStyle(scale: 0.85))
            .accessibilityLabel(reminder.isCompleted ? "Reabrir \(reminder.displayTitle)" : "Concluir \(reminder.displayTitle)")

            VStack(alignment: .leading, spacing: 5) {
                Text(reminder.displayTitle)
                    .font(.body)
                    .fontWeight(.medium)
                    .strikethrough(reminder.isCompleted, color: Theme.inkFaint)
                    .foregroundStyle(reminder.isCompleted ? Theme.inkFaint : Theme.ink)

                HStack(spacing: 8) {
                    ScheduleBadge(summary: reminder.timing(now: now))

                    if reminder.leadMinutes > 0 && !reminder.isCompleted {
                        Label("avisa \(reminder.leadMinutes) min antes", systemImage: "bell")
                            .font(.caption2)
                            .foregroundStyle(Theme.inkSoft)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture(perform: onEdit)
        }
        .padding(.vertical, 3)
    }
}
