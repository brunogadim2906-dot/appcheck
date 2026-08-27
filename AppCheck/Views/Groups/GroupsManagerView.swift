import SwiftUI
import SwiftData

/// Tela dedicada aos grupos: criar, renomear, reordenar (drag n' drop) e excluir.
struct GroupsManagerView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \ChecklistGroup.sortIndex) private var groups: [ChecklistGroup]
    @Query(sort: \Checklist.sortIndex) private var allChecklists: [Checklist]

    @State private var groupEditor: GroupEditorTarget?
    @State private var groupPendingDeletion: ChecklistGroup?

    private var ungroupedChecklists: [Checklist] {
        allChecklists.filter { $0.group == nil }.sorted { $0.sortIndex < $1.sortIndex }
    }

    var body: some View {
        List {
            if groups.isEmpty {
                Section {
                    EmptyStateView(
                        icon: "folder",
                        title: "Nenhum grupo",
                        message: "Grupos servem para separar suas listas por contexto.",
                        actionTitle: "Novo grupo",
                        action: { groupEditor = .new }
                    )
                    .listRowBackground(Color.clear)
                }
            }

            Section {
                ForEach(groups) { group in
                    HStack(spacing: Theme.spacing) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(group.name)
                                .font(.body)
                                .fontWeight(.medium)
                            Text("\(group.checklists.count) lista(s) · \(group.completedItemCount) de \(group.totalItemCount) itens")
                                .font(.caption)
                                .monospacedDigit()
                                .foregroundStyle(Theme.inkSoft)
                        }
                        Spacer(minLength: 8)
                        if group.totalItemCount > 0 {
                            ProgressRing(progress: group.progress, size: 32, lineWidth: 3)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { groupEditor = .existing(group) }
                    .contextMenu {
                        Button {
                            groupEditor = .existing(group)
                        } label: {
                            Label("Renomear", systemImage: "pencil")
                        }
                        Divider()
                        Button(role: .destructive) {
                            groupPendingDeletion = group
                        } label: {
                            Label("Excluir grupo", systemImage: "trash")
                        }
                    }
                }
                .onDelete { offsets in
                    // Exclusão direta pelo swipe mantém as listas (vão para "Sem grupo").
                    for index in offsets {
                        delete(group: groups[index], keepingChecklists: true)
                    }
                }
                .onMove { source, destination in
                    applyMove(groups, from: source, to: destination)
                }
            } header: {
                if !groups.isEmpty {
                    Text("Arraste para reordenar")
                        .font(.caption)
                        .foregroundStyle(Theme.inkSoft)
                }
            }
            .textCase(nil)
        }
        .listStyle(.insetGrouped)
        .glassList()
        .navigationTitle("Grupos")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Concluído") { dismiss() }
            }
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    groupEditor = .new
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Novo grupo")
            }
        }
        .sheet(item: $groupEditor) { target in
            GroupEditorView(target: target)
        }
        .confirmationDialog(
            "Excluir \"\(groupPendingDeletion?.name ?? "")\"?",
            isPresented: Binding(
                get: { groupPendingDeletion != nil },
                set: { if !$0 { groupPendingDeletion = nil } }
            ),
            titleVisibility: .visible,
            presenting: groupPendingDeletion
        ) { group in
            Button("Excluir grupo e listas", role: .destructive) {
                delete(group: group, keepingChecklists: false)
            }
            Button("Excluir só o grupo") {
                delete(group: group, keepingChecklists: true)
            }
            Button("Cancelar", role: .cancel) {}
        } message: { group in
            Text("O grupo tem \(group.checklists.count) lista(s).")
        }
    }

    private func delete(group: ChecklistGroup, keepingChecklists: Bool) {
        if keepingChecklists {
            var loose = ungroupedChecklists
            for checklist in group.orderedChecklists {
                checklist.group = nil
                checklist.sortIndex = nextSortIndex(in: loose)
                loose.append(checklist)
            }
        }
        context.delete(group)
        reindex(groups.filter { $0 !== group })
        groupPendingDeletion = nil
    }
}

#Preview {
    NavigationStack {
        GroupsManagerView()
    }
    .modelContainer(AppModelContainer.preview())
}
