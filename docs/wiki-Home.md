# Kids Hangman

A friendly hangman game for young kids (Senior Infants to 1st Class, about
age 5–7) as an Omarchy Quattro shell plugin
(`io.github.sumoward.kids-hangman`). Pure QML, fully offline.

## Play

1. Click **🎈 Hangman** in the bar.
2. Pick a subject: Animals, Dinosaurs, Space, Food, Sports, Colours & Shapes,
   or **🌈 All Mix**. Across both levels, there are 170 word-and-clue entries
   (166 distinct words).
3. Pick a level: **🌱 Easy** (short phonetic words) or **🚀 Harder** (longer words).
4. Tap the big letters, or type on the keyboard. Correct letters turn teal;
   wrong letters stay legible with a strikethrough so kids can see what
   they already tried, and the picture builds piece by piece over 8 hearts
   (`♥`/`♡`).
5. **💡 Hint** reveals a clue that stays visible while you guess, but forfeits
   the 5-point no-hint bonus for that round. **🔤 Show letter** reveals one
   letter free (twice per word).
6. Win to see stars and confetti! **▶ Play again** (or Enter/Space) deals the
   next word; `Esc` closes the panel.

Switching subject or level starts a new round; reselecting the active subject
or level keeps your current round. Score (⭐), streak (🔥), and best streak (🏆)
are shown in the header.
Use `1`–`7` to select the subjects in the order above, `[` for Easy and `]`
for Harder, `?` for the hint, and `/` to reveal a letter. If the popup is too
short, scroll, swipe, or use `Page Up` and `Page Down`. `Tab` and `Shift+Tab`
still switch between Omarchy panels.

## Install

Omarchy plugins run unsandboxed as the current user. Review the source and
install only plugins you trust. See [Install and remove](https://github.com/sumoward/omarchy-kids-hangman#install-and-remove)
for the command that installs and places the widget on the bar.

## Settings

- `level`: `easy` (default) or `harder`
- `subject`: `animals` (default), `dinosaurs`, `space`, `food`, `sports`, `colours`, or `mix`

These settings determine the starting subject and level, not the choices you make during play.

## Adding words & testing

Edit `Words.js`: each subject/level is a list of `[WORD, hint]` pairs
(uppercase A–Z only, no duplicates within each subject and level). Validate changes with:

```bash
node --test
```
