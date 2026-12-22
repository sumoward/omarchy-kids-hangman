const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");

const rootDir = path.join(__dirname, "..");

function loadWordsLibrary() {
  const raw = fs.readFileSync(path.join(rootDir, "Words.js"), "utf8");
  assert.ok(raw.startsWith(".pragma library"), "Words.js must begin with .pragma library for QML");
  const js = raw.replace(/^\.pragma library\s*/, "");
  const ctx = {};
  vm.createContext(ctx);
  vm.runInContext(js, ctx);
  return ctx;
}

test("Words.js: 6 subjects + All Mix, valid uppercase A-Z words, hints, no duplicates", () => {
  const lib = loadWordsLibrary();
  assert.equal(lib.subjects.length, 6);
  let total = 0;
  for (const s of lib.subjects) {
    for (const level of ["easy", "harder"]) {
      const words = lib.wordsFor(s.id, level);
      assert.ok(words.length >= 14, `${s.id} ${level} should have at least 14 words`);
      const seen = new Set();
      for (const [word, hint] of words) {
        total += 1;
        assert.match(word, /^[A-Z]+$/, `Invalid word: ${word}`);
        assert.ok(hint && hint.length > 4, `Short hint for ${word}`);
        assert.ok(!seen.has(word), `Duplicate ${word} in ${s.id}/${level}`);
        seen.add(word);
      }
    }
  }
  assert.ok(total >= 168, `Expected >= 168 words, got ${total}`);
  assert.equal(lib.allPickerSubjects().length, 7);
  assert.equal(lib.subjectById("mix").id, "mix");
  assert.ok(lib.wordsFor("mix", "easy").length >= 80);
  assert.ok(lib.wordsFor("mix", "harder").length >= 80);
});

test("manifest.json and QML files are valid and wired correctly", () => {
  const manifest = JSON.parse(fs.readFileSync(path.join(rootDir, "manifest.json"), "utf8"));
  assert.equal(manifest.id, "io.github.sumoward.kids-hangman");
  assert.ok(fs.existsSync(path.join(rootDir, manifest.entryPoints.barWidget)));
  const panel = fs.readFileSync(path.join(rootDir, "Panel.qml"), "utf8");
  assert.ok(panel.includes("function toggle()"), "Panel.qml must define toggle()");
  assert.ok(panel.includes("onGameStateChanged: gallows.requestPaint()"), "Win stars must trigger repaint");
  assert.ok(panel.includes("function revealOneLetter()"), "Show-a-letter helper must exist");
  assert.ok(panel.includes("font.strikeout"), "Wrong keyboard letters should stay legible with strikeout");
});
