import SwiftUI
import SwiftData

/// Edição de um item: título, datas e estado de conclusão.
struct ChecklistItemEditorView: View {
    @Environment(\.dismiss) private var dismiss

    let item: ChecklistItem

    @State private var title = ""
    @State private var startDate: Date?
    @State private var dueDate: Date?
    @State private var isDone = false
    @State private var didLoad = false

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Título do item", text: $title, axis: .vertical)
                        .lineLimit(1...3)
                    Toggle("Concluído", isOn: $isDone)
                }

                ScheduleEditorSection(startDate: $startDate, dueDate: $dueDate)
            }
            .navigationTitle("Editar item")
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
        title = item.title
        startDate = item.startDate
        dueDate = item.dueDate
        isDone = item.isDone
    }

    private func save() {
        guard !trimmedTitle.isEmpty else { return }
        item.title = trimmedTitle
        item.startDate = startDate
        item.dueDate = dueDate
        item.setDone(isDone)
        dismiss()
    }
}
