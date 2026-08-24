import SwiftUI

/// Badge compacto de prazo. Atraso vira badge preenchido (sem uso de cor).
struct ScheduleBadge: View {
    let summary: ScheduleSummary

    var body: some View {
        if summary.isEmpty {
            EmptyView()
        } else {
            HStack(spacing: 4) {
                Image(systemName: summary.urgency.iconName)
                    .imageScale(.small)
                Text(summary.text)
            }
            .font(.caption)
            .fontWeight(summary.urgency.isEmphasized ? .semibold : .regular)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(summary.urgency.isEmphasized ? Color(uiColor: .systemBackground) : Theme.inkSoft)
            .background {
                Capsule()
                    .fill(summary.urgency.isEmphasized ? Theme.ink : Color.clear)
            }
            .overlay {
                Capsule()
                    .strokeBorder(
                        summary.urgency.isEmphasized ? Color.clear : Theme.ink.opacity(0.25),
                        lineWidth: 1
                    )
            }
            .accessibilityLabel("Prazo: \(summary.text)")
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 8) {
        ScheduleBadge(summary: ScheduleSummary(text: "Atrasado 2 dias · 12/03", urgency: .late))
        ScheduleBadge(summary: ScheduleSummary(text: "Vence hoje", urgency: .attention))
        ScheduleBadge(summary: ScheduleSummary(text: "Até 30/09", urgency: .neutral))
        ScheduleBadge(summary: ScheduleSummary(text: "Concluído", urgency: .done))
    }
    .padding()
}
