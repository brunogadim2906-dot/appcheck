import Foundation
import SwiftData

/// Item individual dentro de uma checklist.
@Model
final class ChecklistItem {
    var id: UUID = UUID()
    var title: String = ""
    var isDone: Bool = false
    var completedAt: Date?
    var sortIndex: Int = 0
    var createdAt: Date = Date.now

    var startDate: Date?
    var dueDate: Date?

    var checklist: Checklist?

    init(
        title: String,
        sortIndex: Int = 0,
        startDate: Date? = nil,
        dueDate: Date? = nil,
        isDone: Bool = false
    ) {
        self.id = UUID()
        self.title = title
        self.sortIndex = sortIndex
        self.createdAt = .now
        self.startDate = startDate
        self.dueDate = dueDate
        self.isDone = isDone
        self.completedAt = isDone ? .now : nil
    }
}

extension ChecklistItem: Orderable {}
extension ChecklistItem: Scheduled {}

extension ChecklistItem {
    func toggle() {
        isDone.toggle()
        completedAt = isDone ? .now : nil
    }

    func setDone(_ done: Bool) {
        guard isDone != done else { return }
        isDone = done
        completedAt = done ? .now : nil
    }

    var scheduleSummary: ScheduleSummary {
        ScheduleFormatter.summary(start: startDate, due: dueDate, isCompleted: isDone)
    }

    var displayTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Sem título" : title
    }
}
