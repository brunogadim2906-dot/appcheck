import SwiftUI
import SwiftData

/// Tela inicial: grupos, checklists soltas e progresso de cada uma.
struct HomeView: View {
    @Environment(\.modelContext) private var context

    @Query(sort: \ChecklistGroup.sortIndex) private var groups: [ChecklistGroup]
    @Query(sort: \Checklist.sortIndex) private var allChecklists: [Checklist]

    @State private var checklistEditor: ChecklistEditorTarget?
    @State private var groupEditor: GroupEditorTarget?
    @State private var showingGroupsManager = false
    @State private var groupPendingDeletion: ChecklistGroup?

    private var ungroupedChecklists: [Checklist] {
        allChecklists.filter { $0.group == nil }.sorted { $0.sortIndex < $1.sortIndex }
    }

    private var isEmpty: Bool { groups.isEmpty && allChecklists.isEmpty }

    var body: some View {
        List {
            if isEmpty {
                Section {
                    EmptyStateView(
                        icon: "checklist",
                        title: "Nenhuma lista ainda",
                        message: "Crie uma checklist avulsa ou organize tudo em grupos como \"Casa\" e \"Compras no mercado\".",
                        actionTitle: "Nova lista",
                        action: { checklistEditor = .new(groupID: nil) }
                    )
                    .listRowBackground(Color.clear)
                }
            }

            ForEach(groups) { group in
                groupSection(group)
            }

            if !ungroupedChecklists.isEmpty {
                ungroupedSection
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Minhas listas")
        .navigationBarTitleDisplayMode(.large)
        .toolbar { toolbarContent }
        .sheet(item: $checklistEditor) { target in
            ChecklistEditorView(target: target)
        }
        .sheet(item: $groupEditor) { target in
            GroupEditorView(target: target)
        }
        .sheet(isPresented: $showingGroupsManager) {
            NavigationStack {
                GroupsManagerView()
            }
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
            Text("O grupo tem \(group.checklists.count) lista(s). Você pode manter as listas movendo elas para \"Sem grupo\".")
        }
    }

    // MARK: - Seções

    @ViewBuilder
    private func groupSection(_ group: ChecklistGroup) -> some View {
        let lists = group.orderedChecklists

        Section {
            ForEach(lists) { checklist in
                NavigationLink {
                    ChecklistDetailView(checklist: checklist)
                } label: {
                    ChecklistRow(checklist: checklist)
                }
                .contextMenu { checklistMenu(checklist) }
            }
            .onDelete { offsets in delete(at: offsets, in: lists) }
            .onMove { source, destination in
                applyMove(lists, from: source, to: destination)
            }

            Button {
                checklistEditor = .new(groupID: group.id)
            } label: {
                Label("Nova lista em \(group.name)", systemImage: "plus")
                    .font(.subheadline)
            }
        } header: {
            groupHeader(group)
        }
        .textCase(nil)
    }

    private var ungroupedSection: some View {
        let lists = ungroupedChecklists

        return Section {
            ForEach(lists) { checklist in
                NavigationLink {
                    ChecklistDetailView(checklist: checklist)
                } label: {
                    ChecklistRow(checklist: checklist)
                }
                .contextMenu { checklistMenu(checklist) }
            }
            .onDelete { offsets in delete(at: offsets, in: lists) }
            .onMove { source, destination in
                applyMove(lists, from: source, to: destination)
            }
        } header: {
            Text("Sem grupo")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(Theme.ink)
        }
        .textCase(nil)
    }

    private func groupHeader(_ group: ChecklistGroup) -> some View {
        HStack(spacing: 8) {
            Text(group.name)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(Theme.ink)

            Spacer(minLength: 4)

            if group.totalItemCount > 0 {
                Text("\(group.progressPercent)%")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.inkSoft)
                ProgressRing(progress: group.progress, size: 16, lineWidth: 2, showsLabel: false)
            }

            Menu {
                Button {
                    checklistEditor = .new(groupID: group.id)
                } label: {
                    Label("Nova lista", systemImage: "plus")
                }
                Button {
                    groupEditor = .existing(group)
                } label: {
                    Label("Renomear grupo", systemImage: "pencil")
                }
                Divider()
                Button(role: .destructive) {
                    groupPendingDeletion = group
                } label: {
                    Label("Excluir grupo", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .imageScale(.medium)
                    .foregroundStyle(Theme.inkSoft)
            }
            .accessibilityLabel("Opções do grupo \(group.name)")
        }
        .padding(.vertical, 2)
    }

    @ViewBuilder
    private func checklistMenu(_ checklist: Checklist) -> some View {
        Button {
            checklistEditor = .existing(checklist)
        } label: {
            Label("Editar lista", systemImage: "pencil")
        }

        Menu {
            Button {
                move(checklist, to: nil)
            } label: {
                Label("Sem grupo", systemImage: checklist.group == nil ? "checkmark" : "tray")
            }
            ForEach(groups) { group in
                Button {
                    move(checklist, to: group)
                } label: {
                    Label(group.name, systemImage: checklist.group?.id == group.id ? "checkmark" : "folder")
                }
            }
        } label: {
            Label("Mover para", systemImage: "folder")
        }

        Divider()

        Button(role: .destructive) {
            delete(checklist)
        } label: {
            Label("Excluir lista", systemImage: "trash")
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            EditButton()
        }
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Button {
                    checklistEditor = .new(groupID: nil)
                } label: {
                    Label("Nova lista", systemImage: "checklist")
                }
                Button {
                    groupEditor = .new
                } label: {
                    Label("Novo grupo", systemImage: "folder.badge.plus")
                }
                Divider()
                Button {
                    showingGroupsManager = true
                } label: {
                    Label("Gerenciar grupos", systemImage: "slider.horizontal.3")
                }
            } label: {
                Image(systemName: "plus")
            }
            .accessibilityLabel("Adicionar")
        }
    }

    // MARK: - Ações

    private func delete(at offsets: IndexSet, in lists: [Checklist]) {
        let removed = offsets.map { lists[$0] }
        for checklist in removed {
            context.delete(checklist)
        }
        let remaining = lists.filter { candidate in
            !removed.contains(where: { $0 === candidate })
        }
        reindex(remaining)
    }

    private func delete(_ checklist: Checklist) {
        let siblings = checklist.group?.orderedChecklists ?? ungroupedChecklists
        context.delete(checklist)
        reindex(siblings.filter { $0 !== checklist })
    }

    private func move(_ checklist: Checklist, to group: ChecklistGroup?) {
        guard checklist.group !== group else { return }
        let previousSiblings = (checklist.group?.orderedChecklists ?? ungroupedChecklists)
            .filter { $0 !== checklist }
        let destination = group?.orderedChecklists ?? ungroupedChecklists

        checklist.group = group
        checklist.sortIndex = nextSortIndex(in: destination.filter { $0 !== checklist })
        reindex(previousSiblings)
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
        HomeView()
    }
    .modelContainer(AppModelContainer.preview())
}
