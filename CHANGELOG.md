# Changelog

## [Unreleased]

- Prevent accidental round resets when reselecting the active subject or level,
  fall back to valid starting settings, and avoid immediate repeats whenever another word is available.
- Add panel scrolling and keyboard shortcuts for hints, letter reveals, subject
  and level selection. Keep wrong guesses legible and fix the Canvas hill and shoes.
- Test the shared game logic in CI and pin GitHub Actions dependencies.
- Clarify installation, private security reporting, and the vocabulary count:
  170 word-and-clue entries (166 distinct words).

## 0.2.0 — 2026-12-22

### Fixed

- Fixed win celebration stars never painting on the Canvas (`gallows.requestPaint()`
  is now triggered when `gameState` changes to `"won"`).
- Fixed hints disappearing on the next letter guess by giving hints their own
  persistent banner below the word blanks.
- Fixed wrong keyboard keys turning into unreadable `✕` symbols — guessed wrong
  letters now stay visible with a clear strikethrough so kids can see which
  letters they already tried.
- Fixed Canvas layout on HiDPI screens by scaling drawing commands from a
  normalized `234×224` virtual canvas.
- Added explicit `toggle()` method to `Panel.qml` matching `BarWidget.qml`.

### Added

- Added **🔤 Show letter** helper (2 free letter reveals per word without losing
  a heart).
- Added **🌈 All Mix** subject and expanded word lists from 124 to **170 words**
  across all six subjects.
- Added filled/empty hearts (`♥`/`♡`) remaining-tries display, win confetti +
  stars celebration on the Canvas, and hover/press tactile animations.
- Added automated `node --test tests/words.test.js` validation suite and GitHub
  Actions CI workflow.

## 0.1.0 — 2026-12-22

- First release: six subjects (animals, dinosaurs, space, food, sports,
  colours & shapes), 124 words with hints, Easy and Harder levels, picture
  that builds piece by piece, big tappable letter keyboard, score/streak.
