import Foundation
import SwiftData

enum Store {
    static var schema: Schema {
        Schema([Document.self, Bookmark.self])
    }

    static func makeContainer() -> ModelContainer {
        let schema = schema
        do {
            let config = ModelConfiguration("ReadAble", schema: schema)
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            return try! ModelContainer(for: schema, configurations: [config])
        }
    }

    static func makeInMemoryContainer() -> ModelContainer {
        let schema = schema
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try! ModelContainer(for: schema, configurations: [config])
    }
}
