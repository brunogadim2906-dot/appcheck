import SwiftUI
import SwiftData

enum GroupEditorTarget: Identifiable {
    case new
    case existing(ChecklistGroup)

    var id: String {
        switch self {
        case .new: return "new-group"
        case .existing(let group): return "edit-group-\(group.id.uuidString)"
        }
    }

    var isNew: Bool {
        if case .new = self { return true }
        return false
    }
}

/// Criação e renomeação de grupos.
struct GroupEditorView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \ChecklistGroup.sortIndex) private var groups: [ChecklistGroup]

    let target: GroupEditorTarget

    @State private var name = ""
    @State private var didLoad = false
    @FocusState private var nameFocused: Bool

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Nome do grupo", text: $name)
                        .focused($nameFocused)
                        .submitLabel(.done)
                        .onSubmit(save)
                } footer: {
                    Text("Ex.: \"Casa\", \"Compras no mercado\", \"Trabalho\".")
                }
            }
            .navigationTitle(target.isNew ? "Novo grupo" : "Renomear grupo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar", action: save)
                        .fontWeight(.semibold)
                        .disabled(trimmedName.isEmpty)
                }
            }
            .onAppear(perform: load)
        }
        .tint(Theme.limeInk)
        .presentationDetents([.medium])
    }

    private func load() {
        guard !didLoad else { return }
        didLoad = true
        if case .existing(let group) = target {
            name = group.name
        }
        nameFocused = true
    }

    private func save() {
        guard !trimmedName.isEmpty else { return }
        switch target {
        case .new:
            let group = ChecklistGroup(name: trimmedName, sortIndex: nextSortIndex(in: groups))
            context.insert(group)
        case .existing(let group):
            group.name = trimmedName
        }
        dismiss()
    }
}
