import SwiftUI

struct ChecklistItemRow: View {
    let item: ChecklistItem
    let onToggle: () -> Void
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Theme.spacing) {
            Button(action: onToggle) {
                CheckMark(isOn: item.isDone, size: 24)
            }
            .buttonStyle(PressableStyle(scale: 0.85))
            .accessibilityLabel(item.isDone ? "Desmarcar \(item.displayTitle)" : "Marcar \(item.displayTitle)")

            VStack(alignment: .leading, spacing: 5) {
                Text(item.displayTitle)
                    .font(.body)
                    .fontWeight(item.isDone ? .medium : .semibold)
                    .strikethrough(item.isDone, color: Theme.inkFaint)
                    .foregroundStyle(item.isDone ? Theme.inkFaint : Theme.ink)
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
