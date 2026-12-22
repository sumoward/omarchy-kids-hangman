# Kids Hangman

[![License: MIT](https://img.shields.io/badge/License-MIT-1f7a4c.svg)](LICENSE)
[![Omarchy](https://img.shields.io/badge/Omarchy-Quattro-2b6777.svg)](https://omarchy.org)

A friendly hangman game for young kids, as an [Omarchy Quattro](https://omarchy.org/manual/shell-plugins/) shell plugin (`io.github.sumoward.kids-hangman`). Pure QML — no backend, no network, works fully offline.

Built for Senior Infants to 1st Class (about age 5–7): big tappable letters, short phonetic words at the easy level, and a cheerful picture that builds piece by piece with each wrong guess — gallows, then a smiling character with a teal jumper, waving arms and claret trousers. Win and the stars come out.

![Kids Hangman preview](preview.svg)

## Features

- **Six subjects + All Mix**: 🦁 Animals, 🦕 Dinosaurs, 🚀 Space, 🍎 Food, ⚽ Sports, 🎨 Colours & Shapes, plus 🌈 All Mix — 170 words in total, each with its own hint.
- **Two levels**: 🌱 Easy (short words for Senior Infants) and 🚀 Harder (longer words for 1st Class and up).
- **Picture builds out**: 8 wrong guesses draw the scene piece by piece (base, post, beam, rope, head, body, arms, legs), scaling cleanly on HiDPI displays, with stars and confetti when you win!
- **Big A–Z keyboard** for tapping, plus physical keyboard typing. Correct letters turn teal; wrong letters stay readable with a faded strikethrough so kids can see what they tried.
- **Score, streak, and best streak** (⭐ / 🔥 / 🏆) displayed right in the header.
- **Persistent Hint banner**, two free **🔤 Show letter** reveals per word, visual **♥ / ♡ hearts**, and **New word / Play again**; words don't repeat back to back.
- Financial Times look — salmon paper, ink, claret/teal, serif display — kept kid-friendly.

## Install

```bash
omarchy plugin add https://github.com/sumoward/omarchy-kids-hangman.git --enable
omarchy bar put io.github.sumoward.kids-hangman --section center
omarchy restart shell
```

No build step: the plugin is plain QML and JavaScript.

## Play

- Click **🎈 Hangman** in the bar to open the game.
- Pick a subject and a level, then tap letters or type them on the keyboard.
- **💡 Hint** shows a clue for the word. **🔀 New word** starts a fresh word.
- After a win or loss, **▶ Play again** (or Enter/Space) deals the next word. `Esc` closes the panel.

## Settings

| Key | Values | Default |
| --- | --- | --- |
| `level` | `easy`, `harder` | `easy` |
| `subject` | `animals`, `dinosaurs`, `space`, `food`, `sports`, `colours` | `animals` |

## Adding words

Word lists live in [`Words.js`](Words.js) as `[WORD, hint]` pairs per subject and level. Words must be uppercase A–Z only (no spaces or hyphens).

## Licence

MIT — see [LICENSE](LICENSE).

## Links

- Repository: https://github.com/sumoward/omarchy-kids-hangman
- Wiki: https://github.com/sumoward/omarchy-kids-hangman/wiki
- Pages: https://sumoward.github.io/omarchy-kids-hangman/


## Install and remove

```sh
omarchy plugin add https://github.com/sumoward/omarchy-kids-hangman.git --enable
omarchy plugin remove io.github.sumoward.kids-hangman
```
