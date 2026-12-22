# Kids Hangman

A friendly hangman game for young kids (Senior Infants to 1st Class, about
age 5-7) as an Omarchy Quattro shell plugin
(`io.github.sumoward.kids-hangman`). Pure QML, fully offline.

## Play

1. Click **🎈 Hangman** in the bar.
2. Pick a subject: Animals, Dinosaurs, Space, Food, Sports, or
   Colours & Shapes.
3. Pick a level: Easy (short words) or Harder (longer words).
4. Tap the big letters, or type on the keyboard. Each wrong guess draws
   another piece of the picture — 8 wrong guesses and the game is over.
5. **Hint** shows a clue. **New word / Play again** deals the next word.
   Esc closes the panel.

Score (⭐) and streak (🔥) are kept for the session.

## Install

```bash
omarchy plugin add https://github.com/sumoward/omarchy-kids-hangman.git --enable
omarchy bar put io.github.sumoward.kids-hangman --section center
omarchy restart shell
```

## Settings

- `level`: `easy` (default) or `harder`
- `subject`: `animals` (default), `dinosaurs`, `space`, `food`, `sports`, `colours`

## Adding words

Edit `Words.js`: each subject/level is a list of `[WORD, hint]` pairs.
Words must be uppercase A-Z only.
