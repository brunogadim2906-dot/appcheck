import SwiftUI
import SwiftData

enum PersonEditorTarget: Identifiable {
    case new
    case existing(Person)

    var id: String {
        switch self {
        case .new: return "new-person"
        case .existing(let person): return "edit-person-\(person.id.uuidString)"
        }
    }

    var isNew: Bool {
        if case .new = self { return true }
        return false
    }
}

/// Pessoas são só nomes dentro do grupo — sem conta, sem convite, sem e-mail.
struct PersonEditorView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let group: ExpenseGroup
    let target: PersonEditorTarget

    @State private var name = ""
    @State private var isMe = false
    @State private var didLoad = false
    @FocusState private var nameFocused: Bool

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Nome", text: $name)
                        .focused($nameFocused)
                        .submitLabel(target.isNew ? .next : .done)
                        .onSubmit { if target.isNew { saveAndContinue() } else { save() } }

                    Toggle("Sou eu", isOn: $isMe)
                } footer: {
                    Text(target.isNew
                         ? "O “return” salva e já deixa o campo pronto para o próximo nome."
                         : "Marcar “sou eu” só destaca a pessoa nos resumos.")
                }
            }
            .navigationTitle(target.isNew ? "Adicionar pessoa" : "Editar pessoa")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Concluído") { dismiss() }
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
        if case .existing(let person) = target {
            name = person.name
            isMe = person.isMe
        }
        nameFocused = true
    }

    private func insertPerson() {
        let person = Person(name: trimmedName, sortIndex: nextSortIndex(in: group.orderedPeople), isMe: isMe)
        person.group = group
        context.insert(person)
        if isMe {
            for other in group.orderedPeople where other.id != person.id {
                other.isMe = false
            }
        }
    }

    /// Adiciona e mantém a folha aberta — várias pessoas de uma vez.
    private func saveAndContinue() {
        guard !trimmedName.isEmpty else { return }
        insertPerson()
        name = ""
        isMe = false
        nameFocused = true
    }

    private func save() {
        guard !trimmedName.isEmpty else { return }

        switch target {
        case .new:
            insertPerson()
        case .existing(let person):
            person.name = trimmedName
            person.isMe = isMe
            if isMe {
                for other in group.orderedPeople where other.id != person.id {
                    other.isMe = false
                }
            }
        }

        dismiss()
    }
}
