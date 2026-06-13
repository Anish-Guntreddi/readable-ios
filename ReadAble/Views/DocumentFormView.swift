import SwiftData
import SwiftUI
import UIKit

struct DocumentFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var contentText = ""

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !contentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("Title", text: $title)
                        .accessibilityLabel("Document title")
                        .accessibilityHint("Enter a title for the document")
                }

                Section("Content") {
                    TextEditor(text: $contentText)
                        .frame(minHeight: 200)
                        .accessibilityLabel("Document text")
                        .accessibilityHint("Enter or paste the document body here")

                    Button {
                        pasteFromClipboard()
                    } label: {
                        Label("Paste from Clipboard", systemImage: "doc.on.clipboard")
                    }
                    .accessibilityLabel("Paste from Clipboard")
                    .accessibilityHint("Appends clipboard text to the document body")
                }
            }
            .navigationTitle("New Document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveDocument()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }

    // MARK: - Private helpers

    private func pasteFromClipboard() {
        if let pasted = UIPasteboard.general.string {
            contentText += pasted
        }
    }

    private func saveDocument() {
        let document = Document(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            content: contentText.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        modelContext.insert(document)
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    let container = Store.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return DocumentFormView()
        .modelContainer(container)
        .environment(ReaderSettings())
}
