import Foundation
import SwiftData

@Model
final class Document {
    @Attribute(.unique) var uuid: UUID
    var title: String
    var content: String
    var createdAt: Date
    /// UTF-16 offset into `content` where the reader last stopped.
    var lastReadLocation: Int

    @Relationship(deleteRule: .cascade, inverse: \Bookmark.document)
    var bookmarks: [Bookmark] = []

    init(title: String, content: String, createdAt: Date = .now, lastReadLocation: Int = 0) {
        self.uuid = UUID()
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.lastReadLocation = lastReadLocation
    }
}

@Model
final class Bookmark {
    /// UTF-16 offset into the document's content.
    var location: Int
    var snippet: String
    var createdAt: Date
    var document: Document?

    init(location: Int, snippet: String, createdAt: Date = .now) {
        self.location = location
        self.snippet = snippet
        self.createdAt = createdAt
    }
}
