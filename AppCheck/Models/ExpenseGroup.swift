import Foundation
import SwiftData

/// Um rolê com contas para dividir: "Praia — Ano Novo", "Churrasco do sábado".
@Model
final class ExpenseGroup {
    var id: UUID = UUID()
    var name: String = ""
    var notes: String = ""
    var sortIndex: Int = 0
    var createdAt: Date = Date.now

    @Relationship(deleteRule: .cascade, inverse: \Person.group)
    var people: [Person] = []

    @Relationship(deleteRule: .cascade, inverse: \Expense.group)
    var expenses: [Expense] = []

    init(name: String, notes: String = "", sortIndex: Int = 0) {
        self.id = UUID()
        self.name = name
        self.notes = notes
        self.sortIndex = sortIndex
        self.createdAt = .now
        self.people = []
        self.expenses = []
    }
}

extension ExpenseGroup: Orderable {}

extension ExpenseGroup {
    var orderedPeople: [Person] {
        people.sorted { $0.sortIndex < $1.sortIndex }
    }

    /// Gastos do mais recente para o mais antigo.
    var orderedExpenses: [Expense] {
        expenses.sorted { $0.date > $1.date }
    }

    var totalCents: Int {
        expenses.reduce(0) { $0 + $1.amountCents }
    }

    /// Saldo de cada pessoa: o que pagou menos o que lhe cabe.
    /// Positivo = tem a receber. Negativo = tem a pagar.
    func balances() -> [(person: Person, cents: Int)] {
        orderedPeople.map { person in
            let paid = expenses.filter { $0.paidBy?.id == person.id }.reduce(0) { $0 + $1.amountCents }
            let share = expenses.reduce(0) { $0 + $1.shareCents(for: person) }
            return (person, paid - share)
        }
    }
}
