const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");

function loadQmlLibrary(file) {
  const source = fs.readFileSync(path.join(__dirname, "..", file), "utf8");
  assert.match(source, /^\.pragma library\b/);
  const library = {};
  vm.runInNewContext(source.replace(/^\.pragma library\s*/, ""), library);
  return library;
}

const game = loadQmlLibrary("GameLogic.js");
const words = loadQmlLibrary("Words.js");
const subjects = words.allPickerSubjects();
const first = () => 0;
const settings = (config) => game.normalizeSettings(config, subjects);
const play = (word) => game.newRound(game.initialState(settings()), [[word, "A clue"]], first);

test("startup settings accept all picker subjects and only supported levels", () => {
  for (const { id } of subjects) {
    for (const level of ["easy", "harder"]) {
      const state = game.initialState(settings({ subject: id, level }));
      assert.equal(state.subjectId, id);
      assert.equal(state.level, level);
    }
  }
  for (const config of [undefined, {}, { subject: "typo", level: "Harder" }, { subject: 7, level: null }]) {
    const state = game.initialState(settings(config));
    assert.equal(state.subjectId, "animals");
    assert.equal(state.level, "easy");
  }
  assert.equal(settings({ subject: "typo", level: "harder" }).level, "harder");
  assert.equal(settings({ subject: "space", level: "typo" }).subjectId, "space");
});

test("selecting the active subject or level preserves the round and does not draw a word", () => {
  const playing = game.showHint(game.guess(play("CAT"), "Z"));
  const unexpectedDraw = () => assert.fail("the active selection must not draw a word");
  assert.equal(game.changeSelection(playing, settings({ subject: "animals" }), unexpectedDraw, first), playing);
  assert.equal(game.changeSelection(playing, settings({ level: "easy" }), unexpectedDraw, first), playing);
  const subject = game.changeSelection(playing, settings({ subject: "space" }), words.wordsFor, first);
  assert.equal(subject.subjectId, "space");
  assert.equal(subject.word, "SUN");
  assert.equal(subject.wrong, 0);
  assert.equal(subject.hintShown, false);
  const level = game.changeSelection(subject, settings({ subject: "space", level: "harder" }), words.wordsFor, first);
  assert.equal(level.level, "harder");
  assert.equal(level.word, "PLANET");
});

test("new rounds exclude every copy of the previous word if another spelling is available", () => {
  const previous = play("CAT");
  const pool = [["CAT", "first clue"], ["CAT", "second clue"], ["DOG", "third clue"], ["COW", "fourth clue"]];
  assert.equal(game.newRound(previous, pool, first).word, "DOG");
  assert.equal(game.newRound(previous, pool, () => 0.999).word, "COW");
  const egg = game.changeSelection(play("EGG"), settings({ subject: "dinosaurs" }), words.wordsFor, first);
  assert.equal(egg.word, "BONE");
  assert.equal(previous.word, "CAT");
});

test("an empty selection is inert; a one-word pool can repeat", () => {
  const previous = game.guess(play("CAT"), "Z");
  const unexpectedDraw = () => assert.fail("an empty pool must not call the RNG");
  const empty = game.newRound(previous, [], unexpectedDraw);
  assert.equal(empty.word, "");
  assert.equal(empty.hintText, "");
  assert.equal(empty.wrong, 0);
  assert.match(empty.message, /No words/);
  assert.equal(game.guess(empty, "A"), empty);
  assert.equal(game.showHint(empty), empty);
  assert.equal(game.revealOneLetter(empty, unexpectedDraw), empty);
  const single = game.newRound(previous, [["CAT", "new clue"]], first);
  assert.equal(single.word, "CAT");
  assert.equal(single.hintText, "new clue");
  assert.equal(single.guessed, "");
});

test("guesses accept ASCII letters case-insensitively and ignore duplicates and invalid input", () => {
  const initial = play("BEE");
  const correct = game.guess(initial, "e");
  assert.equal(initial.guessed, "");
  assert.equal(correct.guessed, "E");
  assert.equal(correct.wrong, 0);
  assert.equal(correct.gameState, "playing");
  assert.ok(game.isGuessed(correct, "E"));
  assert.ok(game.isCorrect(correct, "E"));
  const wrong = game.guess(correct, "X");
  assert.equal(wrong.guessed, "EX");
  assert.equal(wrong.wrong, 1);
  assert.match(wrong.message, /No X/);
  for (const invalid of ["e", "x", "", "AB", "!", "é", "ſ", 7, null, undefined]) {
    assert.equal(game.guess(wrong, invalid), wrong);
  }
  assert.equal(game.guess(wrong, "B").gameState, "won");
});

test("hints are persistent, cost the no-hint bonus, and reset on the next round", () => {
  const initial = play("CAT");
  const hinted = game.showHint(initial);
  assert.equal(initial.hintShown, false);
  assert.equal(hinted.hintShown, true);
  assert.equal(hinted.hintText, "A clue");
  assert.equal(game.showHint(hinted), hinted);
  const won = [..."CAT"].reduce(game.guess, hinted);
  assert.equal(won.hintShown, true);
  assert.equal(won.score, 34);
  assert.equal(game.showHint(won), won);
  assert.equal(game.newRound(won, [["DOG", "next clue"]], first).hintShown, false);
  assert.equal([..."CAT"].reduce(game.guess, initial).score, 39);
});

test("show letter reveals one distinct hidden letter twice without costing a try, and can finish a win", () => {
  const initial = play("COCOA");
  const revealed = game.revealOneLetter(initial, () => 0.5);
  assert.equal(revealed.guessed, "O");
  assert.equal(revealed.helpsLeft, 1);
  assert.equal(revealed.wrong, 0);
  assert.match(revealed.message, /free letter: O/);
  const used = game.revealOneLetter(revealed, first);
  assert.equal(used.guessed, "OC");
  assert.equal(used.helpsLeft, 0);
  assert.equal(game.revealOneLetter(used, first), used);
  assert.equal(game.newRound(used, [["CAT", "clue"]], first).helpsLeft, 2);
  const won = game.revealOneLetter(game.guess(play("BEE"), "B"), first);
  assert.equal(won.gameState, "won");
  assert.match(won.message, /Brilliant/);
  assert.equal(won.score, 39);
  assert.equal(game.revealOneLetter(won, first), won);
});

test("win and loss update score, streak, and best, and ignore guesses after the round ends", () => {
  const firstWin = [..."CAT"].reduce(game.guess, play("CAT"));
  assert.equal(firstWin.streak, 1);
  assert.equal(firstWin.bestStreak, 1);
  assert.equal(game.guess(firstWin, "Z"), firstWin);
  const next = game.newRound(firstWin, [["DOG", "clue"]], first);
  const secondWin = [..."XDOG"].reduce(game.guess, next);
  assert.equal(secondWin.score, 75);
  assert.equal(secondWin.streak, 2);
  assert.equal(secondWin.bestStreak, 2);
  const third = game.newRound(secondWin, [["CAT", "clue"]], first);
  const almostLost = [..."BDEFGHI"].reduce(game.guess, third);
  assert.equal(almostLost.gameState, "playing");
  assert.equal(almostLost.wrong, 7);
  const lost = game.guess(almostLost, "J");
  assert.equal(lost.gameState, "lost");
  assert.equal(lost.wrong, 8);
  assert.equal(lost.score, 75);
  assert.equal(lost.streak, 0);
  assert.equal(lost.bestStreak, 2);
  assert.match(lost.message, /The word was CAT/);
  assert.equal(game.guess(lost, "C"), lost);
  assert.equal(game.showHint(lost), lost);
  assert.equal(game.revealOneLetter(lost, first), lost);
});
