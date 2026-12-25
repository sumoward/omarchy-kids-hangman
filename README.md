# Kids Hangman

[![License: MIT](https://img.shields.io/badge/License-MIT-1f7a4c.svg)](LICENSE)
[![Omarchy](https://img.shields.io/badge/Omarchy-Quattro-2b6777.svg)](https://omarchy.org)

A friendly hangman game for young kids, as an [Omarchy Quattro](https://omarchy.org/manual/shell-plugins/) shell plugin (`io.github.sumoward.kids-hangman`). Pure QML — no backend, no network, works fully offline.

Built for Senior Infants to 1st Class (about age 5–7): big tappable letters, short phonetic words at the easy level, and a cheerful picture that builds piece by piece with each wrong guess — gallows, then a smiling character with a teal jumper, waving arms and claret trousers. Win and the stars come out.

![Kids Hangman preview](preview.svg)

## Features

- **Six subjects + All Mix**: 🦁 Animals, 🦕 Dinosaurs, 🚀 Space, 🍎 Food, ⚽ Sports, 🎨 Colours & Shapes, plus 🌈 All Mix — 170 word-and-clue entries (166 distinct words).
- **Two levels**: 🌱 Easy (short words for Senior Infants) and 🚀 Harder (longer words for 1st Class and up).
- **Picture builds out**: 8 wrong guesses draw the scene piece by piece (base, post, beam, rope, head, body, arms, legs), scaling cleanly on HiDPI displays, with stars and confetti when you win!
- **Big A–Z keyboard** for tapping, plus physical keyboard typing. Correct letters turn teal; wrong letters stay readable with a strikethrough so kids can see what they tried.
- **Score, streak, and best streak** (⭐ / 🔥 / 🏆) displayed right in the header.
- **Persistent Hint banner**, two free **🔤 Show letter** reveals per word, visual **♥ / ♡ hearts**, and **New word / Play again**. The game avoids repeating the previous word when another word is available.
- Financial Times look — salmon paper, ink, claret/teal, serif display — kept kid-friendly.

## Install and remove

Omarchy shell plugins run unsandboxed as the current user. Review the source and install only plugins you trust.

```bash
omarchy plugin add https://github.com/sumoward/omarchy-kids-hangman.git --section center
```

On current Omarchy Quattro, `--section center` enables the plugin and places it in the centre of the bar. To reposition an already-placed widget, use `omarchy bar move io.github.sumoward.kids-hangman --section center`. No build step is required.

To remove it:

```bash
omarchy plugin remove io.github.sumoward.kids-hangman
```

## Play

- Click **🎈 Hangman** in the bar to open the game.
- Pick a subject and a level, then tap letters or type them on the keyboard. Switching subject or level starts a new round; reselecting the active subject or level keeps your current round.
- **💡 Hint** shows a clue but forfeits the 5-point no-hint bonus for that round. **🔤 Show letter** reveals a letter (twice per round). **🔀 New word** starts a fresh word.
- After a win or loss, **▶ Play again** deals the next word. If the popup is too short, scroll or swipe to reach all controls.

### Keyboard shortcuts

| Key | Action |
| --- | --- |
| `A`–`Z` | Guess a letter |
| `?` / `/` | Show the hint / reveal a letter |
| `1`–`7` | Animals, Dinosaurs, Space, Food, Sports, Colours & Shapes, All Mix, in that order |
| `[` / `]` | Easy / Harder |
| `Page Up` / `Page Down` | Scroll the popup |
| `Enter` / `Space` | Play again after a win or loss |
| `Esc` | Close the popup |

`Tab` and `Shift+Tab` keep Omarchy’s panel-switching behavior.

## Settings

| Key | Values | Default |
| --- | --- | --- |
| `level` | `easy`, `harder` | `easy` |
| `subject` | `animals`, `dinosaurs`, `space`, `food`, `sports`, `colours`, `mix` (All Mix) | `animals` |

These settings apply when the game opens for the first time. You can switch subjects or levels while playing without changing your defaults.

## Adding words

Word lists live in [`Words.js`](Words.js) as `[WORD, hint]` pairs per subject and level. Words must be uppercase A–Z only (no spaces or hyphens).

## Licence

MIT — see [LICENSE](LICENSE).

## Links

- Repository: https://github.com/sumoward/omarchy-kids-hangman
- [Game guide](docs/wiki-Home.md)
- [Accessibility and keyboard controls](ACCESSIBILITY.md)
