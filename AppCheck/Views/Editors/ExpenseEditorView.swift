import SwiftUI
import SwiftData

enum ExpenseEditorTarget: Identifiable {
    case new
    case existing(Expense)

    var id: String {
        switch self {
        case .new: return "new-expense"
        case .existing(let expense): return "edit-expense-\(expense.id.uuidString)"
        }
    }

    var isNew: Bool {
        if case .new = self { return true }
        return false
    }
}

/// Lançamento de gasto: valor, quem pagou e quem racha.
struct ExpenseEditorView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let group: ExpenseGroup
    let target: ExpenseEditorTarget

    @State private var title = ""
    @State private var amount: Decimal = 0
    @State private var date = Date.now
    @State private var payerID: UUID?
    @State private var selectedIDs: Set<UUID> = []
    @State private var didLoad = false
    @FocusState private var titleFocused: Bool

    private var people: [Person] { group.orderedPeople }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var amountCents: Int { Money.cents(amount) }

    private var canSave: Bool {
        !trimmedTitle.isEmpty && amountCents > 0 && !selectedIDs.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Descrição", text: $title)
                        .focused($titleFocused)

                    TextField("Valor", value: $amount, format: .currency(code: Money.currencyCode))
                        .keyboardType(.decimalPad)
                        .monospacedDigit()

                    DatePicker("Data", selection: $date, displayedComponents: .date)
                }

                Section("Quem pagou") {
                    Picker("Pago por", selection: $payerID) {
                        Text("Ninguém / não registrar").tag(UUID?.none)
                        ForEach(people) { person in
                            Text(person.displayName).tag(UUID?.some(person.id))
                        }
                    }
                }

                Section {
                    HStack {
                        Button("Todos") { selectedIDs = Set(people.map(\.id)) }
                        Spacer()
                        Button("Ninguém") { selectedIDs = [] }
                    }
                    .font(.subheadline)
                    .buttonStyle(.borderless)

                    ForEach(people) { person in
                        Button {
                            toggle(person)
                        } label: {
                            HStack(spacing: Theme.spacing) {
                                Image(systemName: selectedIDs.contains(person.id) ? "checkmark.square.fill" : "square")
                                    .font(.title3)
                                    .foregroundStyle(Theme.ink)
                                Text(person.displayName)
                                    .foregroundStyle(Theme.ink)
                                Spacer()
                                if let share = shareFor(person) {
                                    Text(Money.string(share))
                                        .font(.subheadline)
                                        .monospacedDigit()
                                        .foregroundStyle(Theme.inkSoft)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text("Quem racha")
                } footer: {
                    Text(splitFooter)
                }
            }
            .navigationTitle(target.isNew ? "Novo gasto" : "Editar gasto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar", action: save)
                        .fontWeight(.semibold)
                        .disabled(!canSave)
                }
            }
            .onAppear(perform: load)
        }
        .tint(Theme.ink)
    }

    private var splitFooter: String {
        guard amountCents > 0 else { return "Quem fica de fora não paga nada — dá para deixar alguém do grupo sem entrar no gasto." }
        guard !selectedIDs.isEmpty else { return "Escolha pelo menos uma pessoa para dividir." }
        let parts = Money.shares(amountCents, among: selectedIDs.count)
        let unit = selectedIDs.count == 1 ? "pessoa" : "pessoas"
        var text = "\(Money.string(amountCents)) ÷ \(selectedIDs.count) \(unit) = \(Money.string(parts.first ?? 0)) cada."
        if let last = parts.last, last != parts.first {
            text += " A sobra de centavos vai para os primeiros da lista."
        }
        return text
    }

    private func shareFor(_ person: Person) -> Int? {
        guard selectedIDs.contains(person.id), amountCents > 0 else { return nil }
        let selected = people.filter { selectedIDs.contains($0.id) }
        guard let index = selected.firstIndex(where: { $0.id == person.id }) else { return nil }
        let parts = Money.shares(amountCents, among: selected.count)
        return index < parts.count ? parts[index] : nil
    }

    private func toggle(_ person: Person) {
        if selectedIDs.contains(person.id) {
            selectedIDs.remove(person.id)
        } else {
            selectedIDs.insert(person.id)
        }
    }

    private func load() {
        guard !didLoad else { return }
        didLoad = true

        switch target {
        case .new:
            // O padrão é todo mundo rachando: é o caso mais comum.
            selectedIDs = Set(people.map(\.id))
            payerID = people.first(where: \.isMe)?.id
            titleFocused = true
        case .existing(let expense):
            title = expense.title
            amount = Money.decimal(expense.amountCents)
            date = expense.date
            payerID = expense.paidBy?.id
            selectedIDs = Set(expense.participants.map(\.id))
        }
    }

    private func save() {
        guard canSave else { return }

        let payer = people.first { $0.id == payerID }
        let participants = people.filter { selectedIDs.contains($0.id) }

        switch target {
        case .new:
            let expense = Expense(
                title: trimmedTitle,
                amountCents: amountCents,
                date: date,
                paidBy: payer,
                participants: participants
            )
            expense.group = group
            context.insert(expense)
        case .existing(let expense):
            expense.title = trimmedTitle
            expense.amountCents = amountCents
            expense.date = date
            expense.paidBy = payer
            expense.participants = participants
        }

        dismiss()
    }
}
