# Kids Hangman

A friendly hangman game for young kids (Senior Infants to 1st Class, about
age 5–7) as an Omarchy Quattro shell plugin
(`io.github.sumoward.kids-hangman`). Pure QML, fully offline.

## Play

1. Click **🎈 Hangman** in the bar.
2. Pick a subject: Animals, Dinosaurs, Space, Food, Sports, Colours & Shapes,
   or **🌈 All Mix** (170 words total).
3. Pick a level: **🌱 Easy** (short phonetic words) or **🚀 Harder** (longer words).
4. Tap the big letters, or type on the keyboard. Correct letters turn teal;
   wrong letters stay legible with a faded strikethrough so kids can see what
   they already tried, and the picture builds piece by piece over 8 hearts
   (`♥`/`♡`).
5. **💡 Hint** reveals a persistent clue banner that stays visible while you
   guess. **🔤 Show letter** reveals one letter free (twice per word).
6. Win to see stars and confetti! **▶ Play again** (or Enter/Space) deals the
   next word; `Esc` closes the panel.

Score (⭐), streak (🔥), and best streak (🏆) are shown in the header.

## Install

```bash
omarchy plugin add https://github.com/sumoward/omarchy-kids-hangman.git --enable
omarchy bar put io.github.sumoward.kids-hangman --section center
omarchy restart shell
```

## Settings

- `level`: `easy` (default) or `harder`
- `subject`: `animals` (default), `dinosaurs`, `space`, `food`, `sports`, `colours`, or `mix`

## Adding words & testing

Edit `Words.js`: each subject/level is a list of `[WORD, hint]` pairs
(uppercase A–Z only, no duplicates). Validate changes with:

```bash
node --test tests/words.test.js
```
