import Foundation

/// Uma linha da "lista dos seus gastos": o gasto, por que a pessoa entra nele
/// e quanto ela deve dali.
struct StatementLine: Identifiable {
    let id: UUID
    let title: String
    let date: Date
    let totalCents: Int
    let participantNames: [String]
    let shareCents: Int
    let paidByName: String?
    let personPaid: Bool

    /// A explicação do valor, que é o ponto do documento.
    var explanation: String {
        let count = participantNames.count
        let unit = count == 1 ? "pessoa" : "pessoas"
        let names = participantNames.joined(separator: ", ")
        return "\(Money.string(totalCents)) ÷ \(count) \(unit) (\(names)) = \(Money.string(shareCents))"
    }
}

struct Statement {
    let groupName: String
    let personName: String
    let generatedAt: Date
    let lines: [StatementLine]
    let totalShareCents: Int
    let totalPaidCents: Int

    /// Positivo = tem a receber. Negativo = tem a pagar.
    var balanceCents: Int { totalPaidCents - totalShareCents }

    var balanceDescription: String {
        if balanceCents > 0 { return "Tem a receber \(Money.string(balanceCents))" }
        if balanceCents < 0 { return "Tem a pagar \(Money.string(-balanceCents))" }
        return "Está quite"
    }

    static func build(for person: Person, in group: ExpenseGroup) -> Statement {
        let expenses = group.orderedExpenses.sorted { $0.date < $1.date }

        let lines: [StatementLine] = expenses.compactMap { expense in
            let share = expense.shareCents(for: person)
            let paidByPerson = expense.paidBy?.id == person.id
            guard share > 0 || paidByPerson else { return nil }

            return StatementLine(
                id: expense.id,
                title: expense.displayTitle,
                date: expense.date,
                totalCents: expense.amountCents,
                participantNames: expense.participantNames,
                shareCents: share,
                paidByName: expense.paidBy?.displayName,
                personPaid: paidByPerson
            )
        }

        let totalShare = lines.reduce(0) { $0 + $1.shareCents }
        let totalPaid = expenses
            .filter { $0.paidBy?.id == person.id }
            .reduce(0) { $0 + $1.amountCents }

        return Statement(
            groupName: group.name,
            personName: person.displayName,
            generatedAt: .now,
            lines: lines,
            totalShareCents: totalShare,
            totalPaidCents: totalPaid
        )
    }
}

/// Quem paga quanto para quem, zerando os saldos com o menor número de repasses.
enum Settlement {
    struct Transfer: Identifiable {
        let id = UUID()
        let from: String
        let to: String
        let cents: Int
    }

    static func compute(balances: [(person: Person, cents: Int)]) -> [Transfer] {
        var debtors = balances.filter { $0.cents < 0 }
            .map { (name: $0.person.displayName, cents: -$0.cents) }
            .sorted { $0.cents > $1.cents }
        var creditors = balances.filter { $0.cents > 0 }
            .map { (name: $0.person.displayName, cents: $0.cents) }
            .sorted { $0.cents > $1.cents }

        var transfers: [Transfer] = []
        var i = 0
        var j = 0

        while i < debtors.count && j < creditors.count {
            let amount = min(debtors[i].cents, creditors[j].cents)
            if amount > 0 {
                transfers.append(Transfer(from: debtors[i].name, to: creditors[j].name, cents: amount))
            }
            debtors[i].cents -= amount
            creditors[j].cents -= amount
            if debtors[i].cents == 0 { i += 1 }
            if creditors[j].cents == 0 { j += 1 }
        }

        return transfers
    }
}
