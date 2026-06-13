import SwiftData
import SwiftUI

@main
struct ReadAbleApp: App {
    private let container = Store.makeContainer()
    @State private var settings = ReaderSettings()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(settings)
        }
        .modelContainer(container)
    }
}
