import SwiftUI
import SwiftData

/// Detalhe do grupo de gastos, em três abas: gastos, pessoas e o resumo
/// com saldos e acerto sugerido.
struct ExpenseGroupDetailView: View {
    enum Tab: String, CaseIterable, Identifiable {
        case expenses = "Gastos"
        case people = "Pessoas"
        case summary = "Resumo"
        var id: String { rawValue }
    }

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @Bindable var group: ExpenseGroup

    @State private var tab: Tab = .expenses
    @State private var expenseEditor: ExpenseEditorTarget?
    @State private var personEditor: PersonEditorTarget?
    @State private var statementPerson: Person?
    @State private var showingDeleteConfirmation = false

    var body: some View {
        VStack(spacing: 0) {
            Picker("Seção", selection: $tab) {
                ForEach(Tab.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color(uiColor: .systemBackground))

            Divider()

            switch tab {
            case .expenses: expensesList
            case .people: peopleList
            case .summary: summaryList
            }
        }
        .navigationTitle(group.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarContent }
        .sheet(item: $expenseEditor) { target in
            ExpenseEditorView(group: group, target: target)
        }
        .sheet(item: $personEditor) { target in
            PersonEditorView(group: group, target: target)
        }
        .sheet(item: $statementPerson) { person in
            NavigationStack {
                PersonStatementView(person: person, group: group)
            }
        }
        .confirmationDialog(
            "Excluir \"\(group.name)\"?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Excluir grupo", role: .destructive) {
                context.delete(group)
                dismiss()
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("As \(group.people.count) pessoa(s) e os \(group.expenses.count) gasto(s) vão junto.")
        }
    }

    // MARK: - Gastos

    private var expensesList: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 7) {
                    Text("TOTAL DO GRUPO")
                        .font(AppFont.mono(10, weight: .medium))
                        .tracking(1.8)
                        .foregroundStyle(Theme.inkSoft)
                    Text(Money.string(group.totalCents))
                        .glowNumber(36)
                }
                .padding(.vertical, 6)
            }

            if group.expenses.isEmpty {
                Section {
                    EmptyStateView(
                        icon: "cart",
                        title: "Nenhum gasto",
                        message: group.people.isEmpty
                            ? "Adicione as pessoas primeiro, na aba Pessoas."
                            : "Lance o primeiro gasto e escolha quem racha.",
                        actionTitle: group.people.isEmpty ? "Adicionar pessoas" : "Novo gasto",
                        action: {
                            if group.people.isEmpty { tab = .people } else { expenseEditor = .new }
                        }
                    )
                    .listRowBackground(Color.clear)
                }
            }

            ForEach(group.orderedExpenses) { expense in
                Button {
                    expenseEditor = .existing(expense)
                } label: {
                    ExpenseRow(expense: expense)
                }
                .buttonStyle(.plain)
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        context.delete(expense)
                    } label: {
                        Label("Excluir", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .glassList()
    }

    // MARK: - Pessoas

    private var peopleList: some View {
        List {
            if group.people.isEmpty {
                Section {
                    EmptyStateView(
                        icon: "person.badge.plus",
                        title: "Nenhuma pessoa",
                        message: "Pessoas aqui são só nomes — ninguém precisa instalar nada nem criar conta.",
                        actionTitle: "Adicionar pessoa",
                        action: { personEditor = .new }
                    )
                    .listRowBackground(Color.clear)
                }
            }

            ForEach(group.orderedPeople) { person in
                personRow(person)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            remove(person)
                        } label: {
                            Label("Excluir", systemImage: "trash")
                        }
                    }
                    .contextMenu {
                        Button {
                            personEditor = .existing(person)
                        } label: {
                            Label("Renomear", systemImage: "pencil")
                        }
                        Button {
                            statementPerson = person
                        } label: {
                            Label("Lista dos gastos", systemImage: "doc.text")
                        }
                        Divider()
                        Button(role: .destructive) {
                            remove(person)
                        } label: {
                            Label("Excluir", systemImage: "trash")
                        }
                    }
            }
            .onMove { source, destination in
                applyMove(group.orderedPeople, from: source, to: destination)
            }

            Section {
                Button {
                    personEditor = .new
                } label: {
                    Label("Adicionar pessoa", systemImage: "person.badge.plus")
                }
            }
        }
        .listStyle(.insetGrouped)
        .glassList()
    }

    private func personRow(_ person: Person) -> some View {
        HStack(spacing: Theme.spacing) {
            avatar(person)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(person.displayName)
                        .font(.body)
                        .fontWeight(.medium)
                    if person.isMe {
                        Text("organizador".uppercased())
                            .font(AppFont.mono(9, weight: .medium))
                            .tracking(1.2)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3)
                            .foregroundStyle(Theme.limeInk)
                            .background {
                                Capsule()
                                    .fill(Theme.limeWash)
                                    .overlay { Capsule().strokeBorder(Theme.limeLine, lineWidth: 1) }
                            }
                    }
                }
                Text(shareDescription(person))
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.inkSoft)
            }

            Spacer(minLength: 8)

            Button {
                statementPerson = person
            } label: {
                Image(systemName: "doc.text")
                    .imageScale(.medium)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("Lista de gastos de \(person.displayName)")
        }
        .padding(.vertical, 3)
    }

    private func avatar(_ person: Person) -> some View {
        Text(person.initials)
            .font(AppFont.mono(12.5, weight: .medium))
            .foregroundStyle(Theme.ink)
            .frame(width: 42, height: 42)
            .background {
                Circle()
                    .fill(Theme.panelAlt)
                    .overlay { Circle().strokeBorder(Theme.glassLine, lineWidth: 1) }
            }
    }

    private func shareDescription(_ person: Person) -> String {
        let share = group.expenses.reduce(0) { $0 + $1.shareCents(for: person) }
        let count = group.expenses.filter { $0.includes(person) }.count
        let unit = count == 1 ? "gasto" : "gastos"
        return "\(Money.string(share)) em \(count) \(unit)"
    }

    // MARK: - Resumo

    private var summaryList: some View {
        let balances = group.balances()
        let transfers = Settlement.compute(balances: balances)

        return List {
            Section {
                LabeledContent("Total do grupo", value: Money.string(group.totalCents))
                    .monospacedDigit()
                LabeledContent("Gastos lançados", value: "\(group.expenses.count)")
                LabeledContent("Pessoas", value: "\(group.people.count)")
            }

            if !balances.isEmpty {
                Section {
                    ForEach(balances, id: \.person.id) { entry in
                        HStack {
                            Text(entry.person.displayName)
                                .font(.subheadline)
                            Spacer()
                            Text(balanceText(entry.cents))
                                .font(.subheadline)
                                .fontWeight(entry.cents == 0 ? .regular : .semibold)
                                .monospacedDigit()
                                .foregroundStyle(entry.cents == 0 ? Theme.inkSoft : Theme.ink)
                        }
                    }
                } header: {
                    SectionLabel("Saldos")
                } footer: {
                    Text("Saldo = o que a pessoa pagou menos o que cabe a ela.")
                }
                .textCase(nil)
            }

            if !transfers.isEmpty {
                Section {
                    ForEach(transfers) { transfer in
                        HStack(spacing: 8) {
                            Text(transfer.from)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Image(systemName: "arrow.right")
                                .font(.caption)
                                .foregroundStyle(Theme.inkSoft)
                            Text(transfer.to)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Spacer()
                            Text(Money.string(transfer.cents))
                                .font(.subheadline)
                                .monospacedDigit()
                        }
                    }
                } header: {
                    SectionLabel("Acerto sugerido")
                } footer: {
                    Text("Menor número de repasses para zerar todo mundo.")
                }
                .textCase(nil)
            }
        }
        .listStyle(.insetGrouped)
        .glassList()
    }

    private func balanceText(_ cents: Int) -> String {
        if cents > 0 { return "recebe \(Money.string(cents))" }
        if cents < 0 { return "paga \(Money.string(-cents))" }
        return "quite"
    }

    // MARK: - Toolbar e ações

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Button {
                    expenseEditor = .new
                } label: {
                    Label("Novo gasto", systemImage: "plus.circle")
                }
                Button {
                    personEditor = .new
                } label: {
                    Label("Adicionar pessoa", systemImage: "person.badge.plus")
                }
                Divider()
                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Label("Excluir grupo", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
            .accessibilityLabel("Opções do grupo")
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                if group.people.isEmpty { personEditor = .new } else { expenseEditor = .new }
            } label: {
                Image(systemName: "plus")
            }
            .accessibilityLabel("Novo gasto")
        }
    }

    /// Tirar uma pessoa muda a divisão dos gastos em que ela entrava — o
    /// SwiftData remove a referência e as contas recalculam sozinhas.
    private func remove(_ person: Person) {
        context.delete(person)
        reindex(group.orderedPeople.filter { $0 !== person })
    }
}
