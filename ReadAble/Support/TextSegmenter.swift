import Foundation

/// A paragraph of the document plus its UTF-16 range in the full text.
/// All offsets in this app are UTF-16 (NSRange) because that's what
/// AVSpeechSynthesizer reports.
struct Paragraph: Equatable {
    let text: String
    let range: NSRange
}

/// Pure text math for the reader: paragraph segmentation, range mapping for
/// highlight-follow, progress, and bookmark snippets.
enum TextSegmenter {

    /// Non-empty paragraphs with their UTF-16 ranges in the full text.
    static func paragraphs(in text: String) -> [Paragraph] {
        let nsText = text as NSString
        var result: [Paragraph] = []
        nsText.enumerateSubstrings(
            in: NSRange(location: 0, length: nsText.length),
            options: [.byParagraphs, .substringNotRequired]
        ) { _, range, _, _ in
            let paragraphText = nsText.substring(with: range)
            let trimmed = paragraphText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return }
            result.append(Paragraph(text: paragraphText, range: range))
        }
        return result
    }

    /// Index of the paragraph containing a UTF-16 location.
    static func paragraphIndex(containing location: Int, in paragraphs: [Paragraph]) -> Int? {
        paragraphs.firstIndex { paragraph in
            location >= paragraph.range.location
                && location < paragraph.range.location + paragraph.range.length
        }
    }

    /// Converts a range in the full text into a range local to the paragraph,
    /// or nil when it doesn't fall entirely inside it.
    static func localRange(of globalRange: NSRange, in paragraph: Paragraph) -> NSRange? {
        let local = NSRange(
            location: globalRange.location - paragraph.range.location,
            length: globalRange.length
        )
        guard local.location >= 0, local.location + local.length <= paragraph.range.length else {
            return nil
        }
        return local
    }

    /// Reading progress as a 0...1 fraction.
    static func progress(location: Int, totalLength: Int) -> Double {
        guard totalLength > 0 else { return 0 }
        return min(max(Double(location) / Double(totalLength), 0), 1)
    }

    /// Short snippet starting at a location, for bookmark labels.
    static func snippet(of text: String, at location: Int, maxLength: Int = 60) -> String {
        let nsText = text as NSString
        guard nsText.length > 0 else { return "" }
        let start = min(max(location, 0), nsText.length - 1)
        let length = min(maxLength, nsText.length - start)
        let raw = nsText.substring(with: NSRange(location: start, length: length))
        let cleaned = raw
            .replacingOccurrences(of: "\n", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? "…" : cleaned + (start + length < nsText.length ? "…" : "")
    }
}
