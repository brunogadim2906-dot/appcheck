import SwiftUI

struct ChecklistItemRow: View {
    let item: ChecklistItem
    let onToggle: () -> Void
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Theme.spacing) {
            Button(action: onToggle) {
                Image(systemName: item.isDone ? "checkmark.square.fill" : "square")
                    .font(.title3)
                    .foregroundStyle(Theme.ink)
                    .frame(width: 26, height: 26)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.isDone ? "Desmarcar \(item.displayTitle)" : "Marcar \(item.displayTitle)")

            VStack(alignment: .leading, spacing: 5) {
                Text(item.displayTitle)
                    .font(.body)
                    .strikethrough(item.isDone, color: Theme.inkSoft)
                    .foregroundStyle(item.isDone ? Theme.inkSoft : Theme.ink)
                    .multilineTextAlignment(.leading)

                ScheduleBadge(summary: item.scheduleSummary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture(perform: onEdit)
        }
        .padding(.vertical, 2)
    }
}
