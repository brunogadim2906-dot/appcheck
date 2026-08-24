import Foundation
import SwiftData

/// Um gasto do grupo, dividido igualmente entre os participantes escolhidos.
/// Quem está no grupo mas fora da lista de participantes simplesmente não paga.
@Model
final class Expense {
    var id: UUID = UUID()
    var title: String = ""
    var amountCents: Int = 0
    var date: Date = Date.now
    var notes: String = ""
    var createdAt: Date = Date.now

    var group: ExpenseGroup?

    /// Quem desembolsou. Opcional: dá para só registrar a divisão.
    var paidBy: Person?

    /// Quem racha esse gasto.
    var participants: [Person] = []

    init(
        title: String,
        amountCents: Int,
        date: Date = .now,
        notes: String = "",
        paidBy: Person? = nil,
        participants: [Person] = []
    ) {
        self.id = UUID()
        self.title = title
        self.amountCents = amountCents
        self.date = date
        self.notes = notes
        self.createdAt = .now
        self.paidBy = paidBy
        self.participants = participants
    }
}

extension Expense {
    var displayTitle: String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Sem descrição" : trimmed
    }

    /// Participantes na ordem em que aparecem no grupo, para a conta sair estável.
    var orderedParticipants: [Person] {
        participants.sorted { $0.sortIndex < $1.sortIndex }
    }

    var participantNames: [String] {
        orderedParticipants.map(\.displayName)
    }

    /// Quanto cabe a cada um. A sobra de centavos vai para os primeiros da lista.
    var shareByPersonID: [UUID: Int] {
        let people = orderedParticipants
        let parts = Money.shares(amountCents, among: people.count)
        var result: [UUID: Int] = [:]
        for (index, person) in people.enumerated() where index < parts.count {
            result[person.id] = parts[index]
        }
        return result
    }

    func shareCents(for person: Person) -> Int {
        shareByPersonID[person.id] ?? 0
    }

    func includes(_ person: Person) -> Bool {
        participants.contains { $0.id == person.id }
    }

    /// "R$ 200,00 ÷ 4 pessoas = R$ 50,00"
    var splitDescription: String {
        let count = participants.count
        guard count > 0 else { return "Sem participantes" }
        let parts = Money.shares(amountCents, among: count)
        let unit = count == 1 ? "pessoa" : "pessoas"
        let each = Money.string(parts.first ?? 0)
        return "\(Money.string(amountCents)) ÷ \(count) \(unit) = \(each) cada"
    }
}
