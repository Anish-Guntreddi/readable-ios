import Foundation
import Testing
@testable import ReadAble

struct TextSegmenterTests {

    private let sample = "First paragraph here.\n\nSecond one.\n\n\nThird and final."

    // MARK: paragraphs

    @Test func paragraphsSkipBlankLinesAndKeepRanges() {
        let paragraphs = TextSegmenter.paragraphs(in: sample)
        #expect(paragraphs.count == 3)
        #expect(paragraphs[0].text == "First paragraph here.")
        #expect(paragraphs[1].text == "Second one.")
        #expect(paragraphs[2].text == "Third and final.")

        let nsSample = sample as NSString
        for paragraph in paragraphs {
            #expect(nsSample.substring(with: paragraph.range) == paragraph.text)
        }
    }

    @Test func emptyTextHasNoParagraphs() {
        #expect(TextSegmenter.paragraphs(in: "").isEmpty)
        #expect(TextSegmenter.paragraphs(in: "\n\n  \n").isEmpty)
    }

    @Test func utf16RangesSurviveEmoji() {
        // Emoji are 2 UTF-16 units; ranges must still slice correctly.
        let text = "Smile 😀 wide.\n\nNext paragraph."
        let paragraphs = TextSegmenter.paragraphs(in: text)
        #expect(paragraphs.count == 2)
        let nsText = text as NSString
        #expect(nsText.substring(with: paragraphs[1].range) == "Next paragraph.")
    }

    // MARK: index / range mapping

    @Test func paragraphIndexFindsContainingParagraph() {
        let paragraphs = TextSegmenter.paragraphs(in: sample)
        #expect(TextSegmenter.paragraphIndex(containing: 0, in: paragraphs) == 0)
        let secondStart = paragraphs[1].range.location
        #expect(TextSegmenter.paragraphIndex(containing: secondStart + 3, in: paragraphs) == 1)
        #expect(TextSegmenter.paragraphIndex(containing: 99_999, in: paragraphs) == nil)
    }

    @Test func localRangeMapsGlobalSpokenRange() {
        let paragraphs = TextSegmenter.paragraphs(in: sample)
        let second = paragraphs[1]
        // "one." inside "Second one." — global range of the word "one."
        let global = NSRange(location: second.range.location + 7, length: 4)
        let local = TextSegmenter.localRange(of: global, in: second)
        #expect(local == NSRange(location: 7, length: 4))
        let nsText = second.text as NSString
        #expect(nsText.substring(with: local!) == "one.")
    }

    @Test func localRangeRejectsRangesOutsideParagraph() {
        let paragraphs = TextSegmenter.paragraphs(in: sample)
        let second = paragraphs[1]
        #expect(TextSegmenter.localRange(of: NSRange(location: 0, length: 4), in: second) == nil)
        let overhang = NSRange(location: second.range.location + second.range.length - 2, length: 10)
        #expect(TextSegmenter.localRange(of: overhang, in: second) == nil)
    }

    // MARK: progress

    @Test func progressClampsAndDivides() {
        #expect(TextSegmenter.progress(location: 50, totalLength: 200) == 0.25)
        #expect(TextSegmenter.progress(location: 0, totalLength: 200) == 0)
        #expect(TextSegmenter.progress(location: 999, totalLength: 200) == 1)
        #expect(TextSegmenter.progress(location: 10, totalLength: 0) == 0)
    }

    // MARK: snippet

    @Test func snippetIsShortCleanAndEllipsized() {
        let text = String(repeating: "word ", count: 50)
        let snippet = TextSegmenter.snippet(of: text, at: 0)
        #expect(snippet.hasSuffix("…"))
        #expect(snippet.count <= 62)
        #expect(!snippet.contains("\n"))
    }

    @Test func snippetNearEndDoesNotEllipsize() {
        let text = "Short tail."
        let snippet = TextSegmenter.snippet(of: text, at: 6)
        #expect(snippet == "tail.")
    }

    @Test func snippetOnEmptyTextIsEmpty() {
        #expect(TextSegmenter.snippet(of: "", at: 0) == "")
    }
}
