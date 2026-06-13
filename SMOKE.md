# ReadAble — Manual Smoke Checklist

Run on iPhone 17 Pro simulator (iOS 26.2), fresh install for step 1.

## 1. First launch & seed data
- [ ] Library lists "Why Cities Hum" and "A Short Guide to Reading Slowly" with
      read-time and progress captions.

## 2. TTS + highlight-follow (the headline feature)
- [ ] Open "Why Cities Hum", tap the play button: speech starts and the currently
      spoken word is highlighted, advancing word by word.
- [ ] The view auto-scrolls to keep the current paragraph centered.
- [ ] Pause/resume works; the rate menu (0.75×–2×) audibly changes speed.
- [ ] Tap a later paragraph: reading jumps there ("Read from here").
- [ ] Leave and reopen the document: progress bar reflects the saved position and
      play resumes from it.

## 3. Typography & contrast
- [ ] Text Settings: font size slider changes the rendered text live.
- [ ] Line and letter spacing sliders take effect.
- [ ] Sepia and High Contrast themes restyle background/text/highlight.
- [ ] Easy-Read Font toggle switches to the rounded, heavier face.

## 4. Bookmarks
- [ ] Add Bookmark during playback; the Bookmarks sheet lists snippet + % through.
- [ ] Tapping a bookmark jumps the reader to that position.

## 5. Import
- [ ] + → New / Paste Text: paste a paragraph, save, it opens and reads aloud.
- [ ] + → Import .txt File: a plain-text file imports with the filename as title.

## 6. Accessibility audit (documented evidence)
Xcode → Open Developer Tool → Accessibility Inspector, target the simulator:
- [ ] Run an audit on Library and Reader screens: zero critical issues
      (all controls labeled; contrast passes in High Contrast theme).
- [ ] VoiceOver walkthrough (simulator: Settings → Accessibility → VoiceOver, or
      use the Inspector's simulated cursor): Library rows announce title + progress;
      reader controls announce "Read Aloud", "Add Bookmark", "Speech Rate",
      "Reading progress, N percent"; paragraphs read in order; the per-paragraph
      custom action "Read from here" is exposed.
- [ ] Dynamic Type: controls scale with system text size (reader body uses the
      app's own size slider by design).

## Known limitations
- "Easy-Read" is a system rounded face with generous spacing, not the OpenDyslexic
  font (no bundled third-party fonts in v1).
- Import is paste + .txt files; the share-extension target is deferred (the PRD's
  out-list already excludes scraping/EPUB).
