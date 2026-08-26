import SwiftUI
import SwiftData

enum ExpenseGroupEditorTarget: Identifiable {
    case new
    case existing(ExpenseGroup)

    var id: String {
        switch self {
        case .new: return "new-expense-group"
        case .existing(let group): return "edit-expense-group-\(group.id.uuidString)"
        }
    }

    var isNew: Bool {
        if case .new = self { return true }
        return false
    }
}

struct ExpenseGroupEditorView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \ExpenseGroup.sortIndex) private var groups: [ExpenseGroup]

    let target: ExpenseGroupEditorTarget

    @State private var name = ""
    @State private var notes = ""
    @State private var addMe = true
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
                    TextField("Observações (opcional)", text: $notes, axis: .vertical)
                        .lineLimit(1...3)
                } footer: {
                    Text("Ex.: \"Praia — Ano Novo\", \"Churrasco do sábado\".")
                }

                if target.isNew {
                    Section {
                        Toggle("Já me adicionar ao grupo", isOn: $addMe)
                    } footer: {
                        Text("Cria a pessoa \"Você\", que aparece marcada como organizadora nos resumos.")
                    }
                }
            }
            .navigationTitle(target.isNew ? "Novo grupo" : "Editar grupo")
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
    }

    private func load() {
        guard !didLoad else { return }
        didLoad = true
        if case .existing(let group) = target {
            name = group.name
            notes = group.notes
        } else {
            nameFocused = true
        }
    }

    private func save() {
        guard !trimmedName.isEmpty else { return }

        switch target {
        case .new:
            let group = ExpenseGroup(name: trimmedName, notes: notes, sortIndex: nextSortIndex(in: groups))
            context.insert(group)
            if addMe {
                let me = Person(name: "Você", sortIndex: 0, isMe: true)
                me.group = group
                context.insert(me)
            }
        case .existing(let group):
            group.name = trimmedName
            group.notes = notes
        }

        dismiss()
    }
}
