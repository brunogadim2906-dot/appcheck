import SwiftUI

/// Etiqueta de prazo: mono em caixa alta. O que está chegando vem em bloco
/// de lime; o que atrasou, em lavagem vermelha.
struct ScheduleBadge: View {
    let summary: ScheduleSummary

    var body: some View {
        if summary.isEmpty {
            EmptyView()
        } else {
            HStack(spacing: 5) {
                Image(systemName: summary.urgency.iconName)
                    .font(.system(size: 9.5, weight: .bold))
                Text(summary.text.uppercased())
                    .tracking(0.6)
            }
            .font(AppFont.mono(10, weight: .medium))
            .padding(.horizontal, 9)
            .padding(.vertical, 4.5)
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
