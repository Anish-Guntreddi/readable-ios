import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Document.createdAt, order: .reverse) private var documents: [Document]

    @State private var showingForm = false
    @State private var showingImporter = false
    @State private var showingAddDialog = false
    @State private var importErrorMessage: String?
    @State private var showingImportError = false

    var body: some View {
        NavigationStack {
            Group {
                if documents.isEmpty {
                    ContentUnavailableView(
                        "No Documents",
                        systemImage: "book",
                        description: Text("Add an article with the + button.")
                    )
                } else {
                    List {
                        ForEach(documents) { document in
                            NavigationLink(value: document) {
                                DocumentRow(document: document)
                            }
                            .accessibilityLabel(document.title)
                            .accessibilityHint("Open document")
                        }
                        .onDelete(perform: deleteDocuments)
                    }
                }
            }
            .navigationTitle("Library")
            .navigationDestination(for: Document.self) { document in
                ReaderView(document: document)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddDialog = true
                    } label: {
                        Label("Add Document", systemImage: "plus")
                    }
                    .accessibilityLabel("Add Document")
                    .accessibilityHint("Choose to paste text or import a file")
                }
            }
            .confirmationDialog("Add Document", isPresented: $showingAddDialog) {
                Button("New / Paste Text") {
                    showingForm = true
                }
                Button("Import .txt File") {
                    showingImporter = true
                }
                Button("Cancel", role: .cancel) {}
            }
            .sheet(isPresented: $showingForm) {
                DocumentFormView()
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.plainText, .text]
            ) { result in
                handleImport(result: result)
            }
            .alert("Import Failed", isPresented: $showingImportError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(importErrorMessage ?? "An unknown error occurred.")
            }
        }
    }

    // MARK: - Private helpers

    private func deleteDocuments(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(documents[index])
        }
        try? modelContext.save()
    }

    private func handleImport(result: Result<URL, Error>) {
        switch result {
        case .failure(let error):
            importErrorMessage = error.localizedDescription
            showingImportError = true
        case .success(let url):
            let accessed = url.startAccessingSecurityScopedResource()
            defer {
                if accessed { url.stopAccessingSecurityScopedResource() }
            }
            do {
                let text = try String(contentsOf: url, encoding: .utf8)
                let title = url.deletingPathExtension().lastPathComponent
                let document = Document(title: title, content: text)
                modelContext.insert(document)
                try modelContext.save()
            } catch {
                importErrorMessage = error.localizedDescription
                showingImportError = true
            }
        }
    }
}

// MARK: - DocumentRow

private struct DocumentRow: View {
    let document: Document

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(document.title)
                .font(.headline)

            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)

            if readProgress > 0 {
                ProgressView(value: readProgress)
                    .accessibilityLabel("Reading progress for \(document.title)")
                    .accessibilityValue("\(Int(readProgress * 100)) percent")
            }
        }
        .padding(.vertical, 2)
    }

    private var readProgress: Double {
        TextSegmenter.progress(
            location: document.lastReadLocation,
            totalLength: (document.content as NSString).length
        )
    }

    private var subtitle: String {
        let words = wordCount(in: document.content)
        let minutes = max(1, words / 200)
        let percent = Int(readProgress * 100)
        return "\(minutes) min read · \(percent)% read"
    }

    private func wordCount(in text: String) -> Int {
        text.split { $0.isWhitespace || $0.isNewline }.count
    }
}

// MARK: - Preview

#Preview {
    let container = Store.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return LibraryView()
        .modelContainer(container)
        .environment(ReaderSettings())
}
