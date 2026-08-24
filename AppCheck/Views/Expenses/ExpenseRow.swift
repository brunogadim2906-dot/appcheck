import SwiftUI

struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(expense.displayTitle)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 8)
                Text(Money.string(expense.amountCents))
                    .font(.body)
                    .fontWeight(.semibold)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
            }

            Text(expense.splitDescription)
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(Theme.inkSoft)

            HStack(spacing: 6) {
                if let payer = expense.paidBy {
                    Label("pagou \(payer.displayName)", systemImage: "creditcard")
                        .font(.caption2)
                        .foregroundStyle(Theme.inkSoft)
                }
                Text(ScheduleFormatter.shortDate(expense.date))
                    .font(.caption2)
                    .foregroundStyle(Theme.inkSoft)
            }

            if !expense.participants.isEmpty {
                Text(expense.participantNames.joined(separator: ", "))
                    .font(.caption2)
                    .foregroundStyle(Theme.inkSoft)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 3)
        .contentShape(Rectangle())
    }
}
