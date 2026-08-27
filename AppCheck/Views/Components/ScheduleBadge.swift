import SwiftUI

/// Etiqueta de prazo em vidro. O texto é sempre neutro — quem sinaliza é o
/// ícone, que só acende quando o prazo está chegando.
struct ScheduleBadge: View {
    let summary: ScheduleSummary

    var body: some View {
        if summary.isEmpty {
            EmptyView()
        } else {
            HStack(spacing: 5) {
                Image(systemName: summary.urgency.iconName)
                    .font(.system(size: 9.5, weight: .bold))
                    .foregroundStyle(summary.urgency.iconColor)
                Text(summary.text.uppercased())
                    .tracking(0.7)
                    .foregroundStyle(summary.urgency.foreground)
            }
            .font(AppFont.mono(9.5, weight: .medium))
            .padding(.horizontal, 9)
            .padding(.vertical, 4.5)
            .background {
                Capsule()
                    .fill(summary.urgency.background)
                    .overlay {
                        Capsule().strokeBorder(summary.urgency.border, lineWidth: 1)
                    }
            }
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
