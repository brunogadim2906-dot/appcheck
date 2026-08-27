import SwiftUI
import SwiftData

/// Aba de gastos: os grupos ("Praia — Ano Novo", "Churrasco do sábado").
struct ExpenseGroupsView: View {
    @Environment(\.modelContext) private var context

    @Query(sort: \ExpenseGroup.sortIndex) private var groups: [ExpenseGroup]

    @State private var editor: ExpenseGroupEditorTarget?

    var body: some View {
        List {
            if groups.isEmpty {
                Section {
                    EmptyStateView(
                        icon: "person.2",
                        title: "Nenhum grupo de gastos",
                        message: "Crie um grupo, adicione as pessoas e lance os gastos. O app divide e monta a lista de cada um.",
                        actionTitle: "Novo grupo",
                        action: { editor = .new }
                    )
                    .listRowBackground(Color.clear)
                }
            }

            ForEach(groups) { group in
                NavigationLink {
                    ExpenseGroupDetailView(group: group)
                } label: {
                    row(group)
                }
                .contextMenu {
                    Button {
                        editor = .existing(group)
                    } label: {
                        Label("Editar grupo", systemImage: "pencil")
                    }
                    Divider()
                    Button(role: .destructive) {
                        delete(group)
                    } label: {
                        Label("Excluir grupo", systemImage: "trash")
                    }
                }
            }
            .onDelete(perform: deleteAt)
            .onMove { source, destination in
                applyMove(groups, from: source, to: destination)
            }
        }
        .listStyle(.insetGrouped)
        .glassList()
        .navigationTitle("Gastos")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { EditButton() }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    editor = .new
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Novo grupo de gastos")
            }
        }
        .sheet(item: $editor) { target in
            ExpenseGroupEditorView(target: target)
        }
    }

    private func row(_ group: ExpenseGroup) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(group.name)
                .font(.body)
                .fontWeight(.medium)

            HStack(spacing: 8) {
                Text(Money.string(group.totalCents))
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                Text("·")
                    .font(.caption)
                    .foregroundStyle(Theme.inkSoft)
                Text(peopleDescription(group))
                    .font(.caption)
                    .foregroundStyle(Theme.inkSoft)
            }
        }
        .padding(.vertical, 3)
    }

    private func peopleDescription(_ group: ExpenseGroup) -> String {
        let people = group.people.count
        let expenses = group.expenses.count
        let peopleUnit = people == 1 ? "pessoa" : "pessoas"
        let expenseUnit = expenses == 1 ? "gasto" : "gastos"
        return "\(people) \(peopleUnit) · \(expenses) \(expenseUnit)"
    }

    private func deleteAt(_ offsets: IndexSet) {
        let removed = offsets.map { groups[$0] }
        for group in removed { context.delete(group) }
        reindex(groups.filter { candidate in !removed.contains(where: { $0 === candidate }) })
    }

    private func delete(_ group: ExpenseGroup) {
        context.delete(group)
        reindex(groups.filter { $0 !== group })
    }
}

#Preview {
    NavigationStack {
        ExpenseGroupsView()
    }
    .modelContainer(AppModelContainer.preview())
}
