import SwiftUI

/// Linha de checklist na home: título, contagem, prazo e anel de progresso.
struct ChecklistRow: View {
    let checklist: Checklist

    var body: some View {
        HStack(spacing: Theme.spacing) {
            VStack(alignment: .leading, spacing: 5) {
                Text(checklist.displayTitle)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Text(checklist.progressDescription)
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(Theme.inkSoft)

                    ScheduleBadge(summary: checklist.scheduleSummary)
                }
            }

            Spacer(minLength: 8)

            ProgressRing(progress: checklist.progress)
        }
        .padding(.vertical, 3)
        .contentShape(Rectangle())
    }
}
