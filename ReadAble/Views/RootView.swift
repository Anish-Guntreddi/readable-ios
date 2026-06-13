import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        LibraryView()
            .task {
                SeedData.seedIfNeeded(context: modelContext)
            }
    }
}

#Preview {
    RootView()
        .modelContainer(Store.makeInMemoryContainer())
        .environment(ReaderSettings())
}
