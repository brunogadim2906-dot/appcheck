import SwiftUI
import SwiftData

@main
struct AppCheckApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(AppModelContainer.shared)
    }
}

enum AppModelContainer {
    static let schema = Schema([
        ChecklistGroup.self,
        Checklist.self,
        ChecklistItem.self,
        Reminder.self,
        ExpenseGroup.self,
        Person.self,
        Expense.self
    ])

    static let shared: ModelContainer = {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Não foi possível criar o ModelContainer: \(error)")
        }
    }()

    /// Container em memória usado pelos previews.
    static func preview() -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])
            SampleData.seed(in: container.mainContext)
            return container
        } catch {
            fatalError("Não foi possível criar o ModelContainer de preview: \(error)")
        }
    }
}
