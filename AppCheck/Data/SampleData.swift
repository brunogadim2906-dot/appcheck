import Foundation
import SwiftData

/// Conteúdo de exemplo criado só no primeiro uso, para o app não abrir vazio.
enum SampleData {
    private static let seededKey = "com.appcheck.didSeedSampleData"

    static func seedIfNeeded(in context: ModelContext) {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: seededKey) else { return }

        let existing = (try? context.fetch(FetchDescriptor<Checklist>())) ?? []
        let existingGroups = (try? context.fetch(FetchDescriptor<ChecklistGroup>())) ?? []
        guard existing.isEmpty && existingGroups.isEmpty else {
            defaults.set(true, forKey: seededKey)
            return
        }

        seed(in: context)
        defaults.set(true, forKey: seededKey)
    }

    static func seed(in context: ModelContext) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let inThreeDays = calendar.date(byAdding: .day, value: 3, to: today)

        let casa = ChecklistGroup(name: "Casa", sortIndex: 0)
        let mercado = ChecklistGroup(name: "Compras no mercado", sortIndex: 1)
        context.insert(casa)
        context.insert(mercado)

        let faxina = Checklist(title: "Faxina do fim de semana", sortIndex: 0, dueDate: inThreeDays, group: casa)
        context.insert(faxina)
        insertItems(["Limpar banheiro", "Arrumar quarto", "Lavar a louça", "Trocar a roupa de cama"], in: faxina, context: context)

        let contas = Checklist(title: "Contas do mês", sortIndex: 1, group: casa)
        context.insert(contas)
        insertItems(["Luz", "Água", "Internet"], in: contas, context: context)

        let semana = Checklist(title: "Lista da semana", sortIndex: 0, group: mercado)
        context.insert(semana)
        insertItems(["Ketchup", "Arroz", "Carne", "Café", "Detergente"], in: semana, context: context)

        try? context.save()
    }

    private static func insertItems(_ titles: [String], in checklist: Checklist, context: ModelContext) {
        for (index, title) in titles.enumerated() {
            let item = ChecklistItem(title: title, sortIndex: index)
            item.checklist = checklist
            context.insert(item)
        }
    }
}
