import Foundation
import SwiftData

/// Pessoa dentro de um grupo de gastos. Não é conta de usuário — é só um nome
/// que serve para amarrar quem entra em cada gasto.
@Model
final class Person {
    var id: UUID = UUID()
    var name: String = ""
    var sortIndex: Int = 0
    var createdAt: Date = Date.now

    /// Marca quem está organizando (aparece como "Você" nos resumos).
    var isMe: Bool = false

    var group: ExpenseGroup?

    @Relationship(inverse: \Expense.participants)
    var sharedExpenses: [Expense] = []

    @Relationship(inverse: \Expense.paidBy)
    var paidExpenses: [Expense] = []

    init(name: String, sortIndex: Int = 0, isMe: Bool = false) {
        self.id = UUID()
        self.name = name
        self.sortIndex = sortIndex
        self.isMe = isMe
        self.createdAt = .now
    }
}

extension Person: Orderable {}

extension Person {
    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Sem nome" : trimmed
    }

    /// Iniciais para o avatar monocromático.
    var initials: String {
        let parts = displayName.split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first }.map(String.init)
        return letters.joined().uppercased()
    }
}
