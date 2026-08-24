import Foundation
import SwiftData

/// Uma checklist ("Limpar banheiro", "Compras da semana"...), com itens e prazo próprios.
@Model
final class Checklist {
    var id: UUID = UUID()
    var title: String = ""
    var notes: String = ""
    var sortIndex: Int = 0
    var createdAt: Date = Date.now

    /// Data inicial opcional. Sozinha significa "começa em"; junto com `dueDate` forma um período.
    var startDate: Date?
    /// Prazo final opcional.
    var dueDate: Date?

    var group: ChecklistGroup?

    @Relationship(deleteRule: .cascade, inverse: \ChecklistItem.checklist)
    var items: [ChecklistItem] = []

    init(
        title: String,
        notes: String = "",
        sortIndex: Int = 0,
        startDate: Date? = nil,
        dueDate: Date? = nil,
        group: ChecklistGroup? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.notes = notes
        self.sortIndex = sortIndex
        self.createdAt = .now
        self.startDate = startDate
        self.dueDate = dueDate
        self.group = group
        self.items = []
    }
}

extension Checklist: Orderable {}
extension Checklist: Scheduled {}

extension Checklist {
    var orderedItems: [ChecklistItem] {
        items.sorted { $0.sortIndex < $1.sortIndex }
    }

    var totalCount: Int { items.count }

    var completedCount: Int { items.filter(\.isDone).count }

    /// Percentual de conclusão em 0...1.
    var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(completedCount) / Double(totalCount)
    }

    var progressPercent: Int {
        Int((progress * 100).rounded())
    }

    var isCompleted: Bool {
        totalCount > 0 && completedCount == totalCount
    }

    var scheduleSummary: ScheduleSummary {
        ScheduleFormatter.summary(start: startDate, due: dueDate, isCompleted: isCompleted)
    }

    var progressDescription: String {
        totalCount == 0 ? "Sem itens" : "\(completedCount) de \(totalCount)"
    }

    var displayTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Sem título" : title
    }
}
