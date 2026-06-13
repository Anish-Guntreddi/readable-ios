import SwiftData
import SwiftUI

/// The reading screen: paragraphs with TTS word-level highlight-follow,
/// typography controls, bookmarks, and persisted reading position.
struct ReaderView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(ReaderSettings.self) private var settings

    let document: Document

    @State private var speech = SpeechController()
    @State private var paragraphs: [Paragraph] = []
    @State private var currentParagraphIndex: Int?
    @State private var showingTypography = false
    @State private var showingBookmarks = false

    private var progress: Double {
        TextSegmenter.progress(
            location: speech.currentRange?.location ?? document.lastReadLocation,
            totalLength: (document.content as NSString).length
        )
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: settings.lineSpacing + 12) {
                    ForEach(Array(paragraphs.enumerated()), id: \.offset) { index, paragraph in
                        ParagraphView(
                            paragraph: paragraph,
                            highlightRange: localHighlight(for: paragraph),
                            settings: settings
                        )
                        .id(index)
                        .accessibilityAction(named: "Read from here") {
                            startReading(from: paragraph.range.location)
                        }
                        .onTapGesture {
                            startReading(from: paragraph.range.location)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(settings.theme.background)
            .onChange(of: currentParagraphIndex) { _, newIndex in
                if let newIndex, speech.isSpeaking {
                    withAnimation {
                        proxy.scrollTo(newIndex, anchor: .center)
                    }
                }
            }
        }
        .navigationTitle(document.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingTypography = true
                } label: {
                    Label("Text Settings", systemImage: "textformat.size")
                }
                .accessibilityHint("Adjust font size, spacing, and contrast")
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingBookmarks = true
                } label: {
                    Label("Bookmarks", systemImage: "bookmark")
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            controls
        }
        .sheet(isPresented: $showingTypography) {
            TypographySheet()
                .environment(settings)
        }
        .sheet(isPresented: $showingBookmarks) {
            BookmarksSheet(document: document) { location in
                jump(to: location)
            }
        }
        .onAppear {
            paragraphs = TextSegmenter.paragraphs(in: document.content)
            currentParagraphIndex = TextSegmenter.paragraphIndex(
                containing: document.lastReadLocation, in: paragraphs
            )
        }
        .onChange(of: speech.currentRange) { _, range in
            guard let range else { return }
            if let index = TextSegmenter.paragraphIndex(containing: range.location, in: paragraphs),
               index != currentParagraphIndex {
                currentParagraphIndex = index
                persistPosition(range.location)
            }
        }
        .onDisappear {
            if let location = speech.currentRange?.location {
                persistPosition(location)
            }
            speech.stop()
        }
    }

    // MARK: controls

    private var controls: some View {
        VStack(spacing: 8) {
            ProgressView(value: progress)
                .accessibilityLabel("Reading progress")
                .accessibilityValue("\(Int((progress * 100).rounded())) percent")
            HStack(spacing: 28) {
                Button {
                    addBookmark()
                } label: {
                    Label("Add Bookmark", systemImage: "bookmark.fill")
                        .labelStyle(.iconOnly)
                        .font(.title3)
                }
                .accessibilityHint("Saves your current position")

                Spacer()

                Button {
                    togglePlayback()
                } label: {
                    Label(
                        playButtonTitle,
                        systemImage: speech.isSpeaking && !speech.isPaused
                            ? "pause.circle.fill"
                            : "play.circle.fill"
                    )
                    .labelStyle(.iconOnly)
                    .font(.system(size: 44))
                }
                .accessibilityLabel(playButtonTitle)

                Button {
                    stopReading()
                } label: {
                    Label("Stop", systemImage: "stop.circle")
                        .labelStyle(.iconOnly)
                        .font(.title3)
                }
                .disabled(!speech.isSpeaking)

                Spacer()

                Menu {
                    ForEach([0.75, 1.0, 1.25, 1.5, 2.0], id: \.self) { rate in
                        Button {
                            speech.rateMultiplier = rate
                        } label: {
                            if speech.rateMultiplier == rate {
                                Label("\(rate.formatted())×", systemImage: "checkmark")
                            } else {
                                Text("\(rate.formatted())×")
                            }
                        }
                    }
                } label: {
                    Label("Speech Rate", systemImage: "gauge.with.dots.needle.50percent")
                        .labelStyle(.iconOnly)
                        .font(.title3)
                }
                .accessibilityValue("\(speech.rateMultiplier.formatted()) times speed")
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private var playButtonTitle: String {
        if speech.isSpeaking {
            return speech.isPaused ? "Resume Reading" : "Pause Reading"
        }
        return "Read Aloud"
    }

    // MARK: highlight mapping

    private func localHighlight(for paragraph: Paragraph) -> NSRange? {
        guard let global = speech.currentRange else { return nil }
        return TextSegmenter.localRange(of: global, in: paragraph)
    }

    // MARK: actions

    private func togglePlayback() {
        if speech.isSpeaking {
            if speech.isPaused {
                speech.resume()
            } else {
                speech.pause()
                if let location = speech.currentRange?.location {
                    persistPosition(location)
                }
            }
        } else {
            startReading(from: document.lastReadLocation)
        }
    }

    private func startReading(from location: Int) {
        speech.speak(text: document.content, from: location)
        persistPosition(location)
    }

    private func stopReading() {
        if let location = speech.currentRange?.location {
            persistPosition(location)
        }
        speech.stop()
    }

    private func jump(to location: Int) {
        speech.stop()
        persistPosition(location)
        currentParagraphIndex = TextSegmenter.paragraphIndex(containing: location, in: paragraphs)
    }

    private func persistPosition(_ location: Int) {
        document.lastReadLocation = location
        try? modelContext.save()
    }

    private func addBookmark() {
        let location = speech.currentRange?.location ?? document.lastReadLocation
        let bookmark = Bookmark(
            location: location,
            snippet: TextSegmenter.snippet(of: document.content, at: location)
        )
        bookmark.document = document
        modelContext.insert(bookmark)
        try? modelContext.save()
    }
}

/// One paragraph with an optional highlighted (currently spoken) word.
private struct ParagraphView: View {
    let paragraph: Paragraph
    let highlightRange: NSRange?
    let settings: ReaderSettings

    var body: some View {
        Text(attributed)
            .font(settings.font)
            .kerning(settings.letterSpacing)
            .lineSpacing(settings.lineSpacing)
            .foregroundStyle(settings.theme.foreground)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var attributed: AttributedString {
        var text = AttributedString(paragraph.text)
        if let highlightRange, let range = Range(highlightRange, in: text) {
            text[range].backgroundColor = settings.theme.highlight
        }
        return text
    }
}

#Preview {
    let container = Store.makeInMemoryContainer()
    let document = Document(
        title: "Preview",
        content: "First paragraph for the preview.\n\nSecond paragraph with more words to read aloud."
    )
    container.mainContext.insert(document)
    return NavigationStack {
        ReaderView(document: document)
    }
    .modelContainer(container)
    .environment(ReaderSettings())
}
