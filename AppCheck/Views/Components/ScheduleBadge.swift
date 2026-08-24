import SwiftUI

/// Badge compacto de prazo. A urgência vira cor de fundo (lime para "está
/// chegando", vermelho suave para atraso) em vez de peso de fonte.
struct ScheduleBadge: View {
    let summary: ScheduleSummary

    var body: some View {
        if summary.isEmpty {
            EmptyView()
        } else {
            HStack(spacing: 5) {
                Image(systemName: summary.urgency.iconName)
                    .font(.system(size: 10, weight: .semibold))
                Text(summary.text)
            }
            .font(.caption)
            .fontWeight(summary.urgency.isEmphasized ? .bold : .semibold)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .foregroundStyle(summary.urgency.foreground)
            .background(summary.urgency.background, in: Capsule())
            .accessibilityLabel("Prazo: \(summary.text)")
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 10) {
        ScheduleBadge(summary: ScheduleSummary(text: "Atrasado 2 dias · 12/03", urgency: .late))
        ScheduleBadge(summary: ScheduleSummary(text: "Vence hoje", urgency: .attention))
        ScheduleBadge(summary: ScheduleSummary(text: "Até 30/09", urgency: .neutral))
        ScheduleBadge(summary: ScheduleSummary(text: "Concluído", urgency: .done))
    }
    .padding()
}
