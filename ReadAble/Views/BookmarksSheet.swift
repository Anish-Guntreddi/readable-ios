import SwiftData
import SwiftUI

struct BookmarksSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let document: Document
    let onSelect: (Int) -> Void

    private var sortedBookmarks: [Bookmark] {
        document.bookmarks.sorted { $0.location < $1.location }
    }

    var body: some View {
        NavigationStack {
            Group {
                if sortedBookmarks.isEmpty {
                    ContentUnavailableView(
                        "No Bookmarks",
                        systemImage: "bookmark",
                        description: Text("Add one from the reader toolbar.")
                    )
                } else {
                    List {
                        ForEach(sortedBookmarks) { bookmark in
                            Button {
                                onSelect(bookmark.location)
                                dismiss()
                            } label: {
                                BookmarkRow(bookmark: bookmark, document: document)
                            }
                            .accessibilityLabel(bookmark.snippet)
                            .accessibilityHint("Jump to this bookmark")
                        }
                        .onDelete(perform: deleteBookmarks)
                    }
                }
            }
            .navigationTitle("Bookmarks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - Private helpers

    private func deleteBookmarks(at offsets: IndexSet) {
        let targets = offsets.map { sortedBookmarks[$0] }
        for bookmark in targets {
            modelContext.delete(bookmark)
        }
        try? modelContext.save()
    }
}

// MARK: - BookmarkRow

private struct BookmarkRow: View {
    let bookmark: Bookmark
    let document: Document

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(bookmark.snippet)
                .font(.body)
                .foregroundStyle(.primary)
                .lineLimit(2)

            Text(caption)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }

    private var caption: String {
        let totalLength = (document.content as NSString).length
        let pct = Int(TextSegmenter.progress(location: bookmark.location, totalLength: totalLength) * 100)
        let date = bookmark.createdAt.formatted(date: .abbreviated, time: .shortened)
        return "\(pct)% through · \(date)"
    }
}

// MARK: - Preview

#Preview {
    let container = Store.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return BookmarksSheet(document: {
        let doc = Document(
            title: "Preview",
            content: "The quick brown fox jumps over the lazy dog. This is a sample sentence for the preview."
        )
        let bookmark = Bookmark(
            location: 10,
            snippet: "quick brown fox jumps over the lazy dog…"
        )
        bookmark.document = doc
        container.mainContext.insert(doc)
        container.mainContext.insert(bookmark)
        return doc
    }()) { location in
        print("Jump to \(location)")
    }
    .modelContainer(container)
    .environment(ReaderSettings())
}
