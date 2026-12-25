# Contributing to omarchy-kids-hangman

Thanks for your interest in contributing to **omarchy-kids-hangman**!

## Workflow

1. Fork the repository and create a topic branch from the default branch.
2. Keep pull requests focused on a single bug fix or enhancement.
3. Run the local verification checks before opening a pull request:

```bash
node --test
python3 -m json.tool manifest.json > /dev/null
```

The Node tests cover round logic, word lists, and manifest wiring. For QML changes,
also try the popup on Omarchy, including keyboard input and scrolling on a short display.

Word-list changes go in `Words.js` as `[WORD, hint]` pairs; words must be
uppercase A-Z only, age-appropriate, and not duplicated within a subject/level.

## Reporting issues

- Search existing issues first to avoid duplicates.
- Include reproduction steps, expected vs. actual behavior, and your environment (OS, runtime/tool versions).
