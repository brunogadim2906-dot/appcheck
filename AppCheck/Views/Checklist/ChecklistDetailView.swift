import SwiftUI
import SwiftData

/// Detalhe da checklist: progresso, prazo e itens (com drag n' drop e adição rápida).
struct ChecklistDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @Bindable var checklist: Checklist

    @State private var newItemTitle = ""
    @State private var editingItem: ChecklistItem?
    @State private var showingChecklistEditor = false
    @State private var showingDeleteConfirmation = false
    @FocusState private var addFieldFocused: Bool

    private var items: [ChecklistItem] { checklist.orderedItems }

    var body: some View {
        List {
            summarySection

            Section {
                if items.isEmpty {
                    Text("Nenhum item ainda. Adicione o primeiro abaixo.")
                        .font(.footnote)
                        .foregroundStyle(Theme.inkSoft)
                }

                ForEach(items) { item in
                    ChecklistItemRow(
                        item: item,
                        onToggle: { toggle(item) },
                        onEdit: { editingItem = item }
                    )
                    .contextMenu {
                        Button {
                            editingItem = item
                        } label: {
                            Label("Editar item", systemImage: "pencil")
                        }
                        Divider()
                        Button(role: .destructive) {
                            delete(item)
                        } label: {
                            Label("Excluir item", systemImage: "trash")
                        }
                    }
                }
                .onDelete(perform: deleteItems)
                .onMove { source, destination in
                    applyMove(items, from: source, to: destination)
                }

                addItemRow
            } header: {
                Text("Itens")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(Theme.ink)
            }
            .textCase(nil)
        }
        .listStyle(.insetGrouped)
        .navigationTitle(checklist.displayTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarContent }
        .sheet(isPresented: $showingChecklistEditor) {
            ChecklistEditorView(target: .existing(checklist))
        }
        .sheet(item: $editingItem) { item in
            ChecklistItemEditorView(item: item)
        }
        .confirmationDialog(
            "Excluir esta lista?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Excluir lista", role: .destructive) {
                deleteChecklist()
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Os \(checklist.totalCount) item(ns) também serão excluídos.")
        }
    }

    // MARK: - Seções

    private var summarySection: some View {
        Section {
            VStack(alignment: .leading, spacing: 10) {
                if !checklist.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(checklist.notes)
                        .font(.subheadline)
                        .foregroundStyle(Theme.inkSoft)
                }

                HStack(spacing: 8) {
                    ScheduleBadge(summary: checklist.scheduleSummary)
                    if let group = checklist.group {
                        Label(group.name, systemImage: "folder")
                            .font(.caption)
                            .foregroundStyle(Theme.inkSoft)
                    }
                }

                ProgressBarView(
                    progress: checklist.progress,
                    caption: "\(checklist.progressPercent)% concluído · \(checklist.progressDescription)"
                )
            }
            .padding(.vertical, 4)
        }
    }

    private var addItemRow: some View {
        HStack(spacing: Theme.spacing) {
            Image(systemName: "plus.circle")
                .font(.title3)
                .foregroundStyle(Theme.inkSoft)
                .frame(width: 26, height: 26)

            TextField("Adicionar item", text: $newItemTitle)
                .focused($addFieldFocused)
                .submitLabel(.done)
                .onSubmit(addItem)

            if !newItemTitle.trimmingCharacters(in: .whitespaces).isEmpty {
                Button("Adicionar", action: addItem)
                    .font(.subheadline)
                    .buttonStyle(.borderless)
            }
        }
        .padding(.vertical, 2)
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            EditButton()
        }
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Button {
                    showingChecklistEditor = true
                } label: {
                    Label("Editar lista", systemImage: "pencil")
                }
                Button {
                    setAllItems(done: true)
                } label: {
                    Label("Marcar todos", systemImage: "checkmark.square")
                }
                Button {
                    setAllItems(done: false)
                } label: {
                    Label("Desmarcar todos", systemImage: "square")
                }
                Divider()
                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Label("Excluir lista", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
            .accessibilityLabel("Opções da lista")
        }
    }

    // MARK: - Ações

    private func addItem() {
        let title = newItemTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }

        let item = ChecklistItem(title: title, sortIndex: nextSortIndex(in: items))
        item.checklist = checklist
        context.insert(item)

        newItemTitle = ""
        addFieldFocused = true
    }

    private func toggle(_ item: ChecklistItem) {
        withAnimation(.snappy) {
            item.toggle()
        }
    }

    private func setAllItems(done: Bool) {
        withAnimation(.snappy) {
            for item in items {
                item.setDone(done)
            }
        }
    }

    private func deleteItems(at offsets: IndexSet) {
        let current = items
        let removed = offsets.map { current[$0] }
        for item in removed {
            context.delete(item)
        }
        let remaining = current.filter { candidate in
            !removed.contains(where: { $0 === candidate })
        }
        reindex(remaining)
    }

    private func delete(_ item: ChecklistItem) {
        let current = items
        context.delete(item)
        reindex(current.filter { $0 !== item })
    }

    private func deleteChecklist() {
        let siblings = (checklist.group?.orderedChecklists ?? []).filter { $0 !== checklist }
        context.delete(checklist)
        reindex(siblings)
        dismiss()
    }
}

#Preview {
    let container = AppModelContainer.preview()
    let checklist = (try? container.mainContext.fetch(FetchDescriptor<Checklist>()))?.first

    NavigationStack {
        if let checklist {
            ChecklistDetailView(checklist: checklist)
        }
    }
    .modelContainer(container)
}
