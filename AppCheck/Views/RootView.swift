import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context

    var body: some View {
        NavigationStack {
            HomeView()
        }
        .tint(Theme.ink)
        .task {
            SampleData.seedIfNeeded(in: context)
        }
    }
}

#Preview {
    RootView()
        .modelContainer(AppModelContainer.preview())
}
