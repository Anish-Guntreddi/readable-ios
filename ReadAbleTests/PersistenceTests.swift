import Foundation
import SwiftData
import Testing
@testable import ReadAble

struct PersistenceTests {

    @Test func readingPositionPersistsAcrossContexts() throws {
        let container = Store.makeInMemoryContainer()
        let context = ModelContext(container)
        let document = Document(title: "T", content: "Some content to read.")
        context.insert(document)
        document.lastReadLocation = 10
        try context.save()

        let again = ModelContext(container)
        let fetched = try again.fetch(FetchDescriptor<Document>()).first
        #expect(fetched?.lastReadLocation == 10)
    }

    @Test func bookmarksCascadeWithDocument() throws {
        let container = Store.makeInMemoryContainer()
        let context = ModelContext(container)
        let document = Document(title: "T", content: "Content with a bookmark spot.")
        context.insert(document)
        let bookmark = Bookmark(location: 8, snippet: "with a bookmark")
        bookmark.document = document
        context.insert(bookmark)
        try context.save()

        #expect(try context.fetchCount(FetchDescriptor<Bookmark>()) == 1)
        context.delete(document)
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<Bookmark>()) == 0)
    }

    @Test func seedCreatesTwoReadableDocuments() throws {
        let container = Store.makeInMemoryContainer()
        let context = ModelContext(container)
        SeedData.seed(context: context)

        let documents = try context.fetch(FetchDescriptor<Document>())
        #expect(documents.count == 2)
        for document in documents {
            #expect(!TextSegmenter.paragraphs(in: document.content).isEmpty)
            #expect(document.lastReadLocation == 0)
        }
    }
}
