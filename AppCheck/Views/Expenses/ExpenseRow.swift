import SwiftUI

struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(expense.displayTitle)
                    .font(AppFont.ui(16.5, weight: .bold))
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 8)
                Text(Money.string(expense.amountCents))
                    .font(AppFont.mono(16, weight: .medium))
                    .foregroundStyle(Theme.ink)
            }

            Text(expense.splitDescription)
                .font(AppFont.mono(11))
                .foregroundStyle(Theme.inkSoft)

            HStack(spacing: 6) {
                if let payer = expense.paidBy {
                    Label("pagou \(payer.displayName)", systemImage: "creditcard")
                        .font(AppFont.mono(10))
                        .foregroundStyle(Theme.inkFaint)
                }
                Text(ScheduleFormatter.shortDate(expense.date))
                    .font(AppFont.mono(10))
                    .foregroundStyle(Theme.inkFaint)
            }

            if !expense.participants.isEmpty {
                Text(expense.participantNames.joined(separator: ", "))
                    .font(AppFont.mono(10))
                    .foregroundStyle(Theme.inkFaint)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 3)
        .contentShape(Rectangle())
    }
}
