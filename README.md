# ReadAble iOS

![Swift 6](https://img.shields.io/badge/Swift-6.0-F05138?logo=swift&logoColor=white) ![iOS 18+](https://img.shields.io/badge/iOS-18%2B-000000?logo=apple&logoColor=white) ![Xcode 26](https://img.shields.io/badge/Xcode-26-1575F9?logo=xcode&logoColor=white) ![Tests](https://img.shields.io/badge/tests-13%20passing-3FB950) ![SwiftUI](https://img.shields.io/badge/SwiftUI-blue)

Accessibility-first reading companion: text-to-speech with word-level
highlight-follow, dyslexia-friendly typography, full VoiceOver support,
bookmarks, and persistent reading progress. Fully offline.

## Screenshots

| Library | Reader + TTS | Typography |
|---|---|---|
| <img src="screenshots/01-library.png" width="200" alt="Library"> | <img src="screenshots/02-reader.png" width="200" alt="Reader + TTS"> | <img src="screenshots/03-typography.png" width="200" alt="Typography"> |

## Features
- Library of imported documents (paste text or import .txt files)
- AVSpeechSynthesizer playback with live word highlighting that follows speech
  and auto-scrolls by paragraph; adjustable rate (0.75×–2×)
- Typography controls: size, line spacing, letter spacing, Easy-Read rounded face,
  sepia/high-contrast themes — all persisted
- Bookmarks with snippets and jump-to-position
- Reading position saved continuously and restored per document
- Every control labeled for VoiceOver; paragraphs expose a "Read from here"
  accessibility action; audit checklist documented in SMOKE.md

## Stack
Swift 6 (default MainActor isolation) · SwiftUI · SwiftData · AVFoundation.
iOS 18.0+, no third-party deps.

## Architecture notes
- All text offsets are UTF-16 (`NSRange`) end to end, because that's what
  `AVSpeechSynthesizer` reports — `TextSegmenter` (pure, tested) handles paragraph
  segmentation, global→local range mapping, progress, and snippets.
- `SpeechController` is a pure `@Observable` MainActor class; an `NSObject`
  delegate proxy forwards AVFoundation callbacks across the isolation boundary.
- When resuming mid-document the utterance starts at an offset; spoken ranges are
  re-based by that offset before highlighting (the bug class the tests target).

## Build & run
```sh
cd ReadAble
xcodegen generate
xcodebuild -project ReadAble.xcodeproj -scheme ReadAble \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
open ReadAble.xcodeproj
```

## Verification
- 13 unit tests: paragraph segmentation (incl. emoji/UTF-16 edges), range mapping,
  progress clamping, snippets, persistence, bookmark cascade, seed sanity
- 2 XCUITest smoke tests: library/reader render; explicit accessibility-label
  contract on every reader control
- SMOKE.md: manual checklist incl. the Accessibility Inspector audit + VoiceOver
  walkthrough evidence steps
