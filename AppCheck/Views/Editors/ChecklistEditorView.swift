import SwiftUI
import SwiftData

enum ChecklistEditorTarget: Identifiable {
    case new(groupID: UUID?)
    case existing(Checklist)

    var id: String {
        switch self {
        case .new(let groupID): return "new-\(groupID?.uuidString ?? "none")"
        case .existing(let checklist): return "edit-\(checklist.id.uuidString)"
        }
    }

    var isNew: Bool {
        if case .new = self { return true }
        return false
    }
}

/// Criação e edição de checklist: título, grupo, observações e datas.
struct ChecklistEditorView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \ChecklistGroup.sortIndex) private var groups: [ChecklistGroup]
    @Query(sort: \Checklist.sortIndex) private var allChecklists: [Checklist]

    let target: ChecklistEditorTarget

    @State private var title = ""
    @State private var notes = ""
    @State private var startDate: Date?
    @State private var dueDate: Date?
    @State private var groupID: UUID?
    @State private var didLoad = false
    @FocusState private var titleFocused: Bool

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var ungroupedChecklists: [Checklist] {
        allChecklists.filter { $0.group == nil }.sorted { $0.sortIndex < $1.sortIndex }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Título da lista", text: $title)
                        .focused($titleFocused)
                        .submitLabel(.done)

                    Picker("Grupo", selection: $groupID) {
                        Text("Sem grupo").tag(UUID?.none)
                        ForEach(groups) { group in
                            Text(group.name).tag(UUID?.some(group.id))
                        }
                    }
                }

                ScheduleEditorSection(startDate: $startDate, dueDate: $dueDate)

                Section("Observações") {
                    TextField("Opcional", text: $notes, axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle(target.isNew ? "Nova lista" : "Editar lista")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar", action: save)
                        .fontWeight(.semibold)
                        .disabled(trimmedTitle.isEmpty)
                }
            }
            .onAppear(perform: load)
        }
        .tint(Theme.limeInk)
    }

    private func load() {
        guard !didLoad else { return }
        didLoad = true

        switch target {
        case .new(let groupID):
            self.groupID = groupID
            titleFocused = true
        case .existing(let checklist):
            title = checklist.title
            notes = checklist.notes
            startDate = checklist.startDate
            dueDate = checklist.dueDate
            groupID = checklist.group?.id
        }
    }

    private func save() {
        guard !trimmedTitle.isEmpty else { return }
        let group = groups.first { $0.id == groupID }

        switch target {
        case .new:
            let siblings = group?.orderedChecklists ?? ungroupedChecklists
            let checklist = Checklist(
                title: trimmedTitle,
                notes: notes,
                sortIndex: nextSortIndex(in: siblings),
                startDate: startDate,
                dueDate: dueDate,
                group: group
            )
            context.insert(checklist)

        case .existing(let checklist):
            checklist.title = trimmedTitle
            checklist.notes = notes
            checklist.startDate = startDate
            checklist.dueDate = dueDate

            if checklist.group !== group {
                let previousSiblings = (checklist.group?.orderedChecklists ?? ungroupedChecklists)
                    .filter { $0 !== checklist }
                let destination = (group?.orderedChecklists ?? ungroupedChecklists)
                    .filter { $0 !== checklist }

                checklist.group = group
                checklist.sortIndex = nextSortIndex(in: destination)
                reindex(previousSiblings)
            }
        }

        dismiss()
    }
}

#Preview {
    ChecklistEditorView(target: .new(groupID: nil))
        .modelContainer(AppModelContainer.preview())
}
