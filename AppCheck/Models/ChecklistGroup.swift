import Foundation
import SwiftData

/// Grupo que divide as checklists por contexto ("Casa", "Compras no mercado"...).
@Model
final class ChecklistGroup {
    var id: UUID = UUID()
    var name: String = ""
    var sortIndex: Int = 0
    var createdAt: Date = Date.now

    @Relationship(deleteRule: .cascade, inverse: \Checklist.group)
    var checklists: [Checklist] = []

    init(name: String, sortIndex: Int = 0) {
        self.id = UUID()
        self.name = name
        self.sortIndex = sortIndex
        self.createdAt = .now
        self.checklists = []
    }
}

extension ChecklistGroup: Orderable {}

extension ChecklistGroup {
    var orderedChecklists: [Checklist] {
        checklists.sorted { $0.sortIndex < $1.sortIndex }
    }

    /// Total de itens somando todas as checklists do grupo.
    var totalItemCount: Int {
        checklists.reduce(0) { $0 + $1.totalCount }
    }

    var completedItemCount: Int {
        checklists.reduce(0) { $0 + $1.completedCount }
    }

    /// Progresso agregado do grupo (0...1).
    var progress: Double {
        guard totalItemCount > 0 else { return 0 }
        return Double(completedItemCount) / Double(totalItemCount)
    }

    var progressPercent: Int {
        Int((progress * 100).rounded())
    }
}
