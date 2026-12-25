.pragma library

function normalizeSettings(settings, subjects) {
    var config = settings || {}
    return {
        subjectId: subjects.some(function(subject) { return subject.id === config.subject })
            ? config.subject : "animals",
        level: config.level === "harder" ? "harder" : "easy"
    }
}

function initialState(settings) {
    return {
        subjectId: settings.subjectId,
        level: settings.level,
        word: "",
        hintText: "",
        hintShown: false,
        helpsLeft: 2,
        guessed: "",
        wrong: 0,
        maxWrong: 8,
        gameState: "playing",
        message: "",
        score: 0,
        streak: 0,
        bestStreak: 0
    }
}

function newRound(state, words, random) {
    var alternatives = words.filter(function(entry) { return entry[0] !== state.word })
    var candidates = alternatives.length ? alternatives : words
    var pick = candidates.length ? candidates[Math.floor(random() * candidates.length)] : null
    return Object.assign({}, state, {
        word: pick ? pick[0] : "",
        hintText: pick ? pick[1] : "",
        hintShown: false,
        helpsLeft: 2,
        guessed: "",
        wrong: 0,
        gameState: "playing",
        message: pick ? "Tap or type a letter!" : "No words for this selection."
    })
}

function changeSelection(state, settings, wordsFor, random) {
    if (state.subjectId === settings.subjectId && state.level === settings.level) return state
    var next = Object.assign({}, state, settings)
    return newRound(next, wordsFor(next.subjectId, next.level), random)
}

function isGuessed(state, letter) {
    return state.guessed.indexOf(letter) !== -1
}

function isCorrect(state, letter) {
    return state.word.indexOf(letter) !== -1
}

function guess(state, input) {
    if (state.gameState !== "playing" || !state.word) return state
    if (typeof input !== "string" || !/^[A-Za-z]$/.test(input)) return state
    var letter = input.toUpperCase()
    if (isGuessed(state, letter)) return state

    var next = Object.assign({}, state, { guessed: state.guessed + letter })
    if (isCorrect(state, letter)) {
        var solved = state.word.split("").every(function(c) { return isGuessed(next, c) })
        if (solved) {
            next.gameState = "won"
            next.streak++
            next.bestStreak = Math.max(next.streak, next.bestStreak)
            var pts = 10 + (next.maxWrong - next.wrong) * 3 + (next.hintShown ? 0 : 5)
            next.score += pts
            next.message = "🎉 Brilliant! The word is " + next.word + " (+" + pts + " ⭐)"
        } else {
            next.message = "Yes! There is a " + letter + "!"
        }
    } else {
        next.wrong++
        if (next.wrong >= next.maxWrong) {
            next.gameState = "lost"
            next.streak = 0
            next.message = "Good try! The word was " + next.word + ". Play another!"
        } else {
            next.message = "No " + letter + " — try another letter!"
        }
    }
    return next
}

function showHint(state) {
    if (state.gameState !== "playing" || !state.word || state.hintShown) return state
    return Object.assign({}, state, { hintShown: true })
}

function revealOneLetter(state, random) {
    if (state.gameState !== "playing" || state.helpsLeft <= 0) return state
    var hidden = []
    for (var i = 0; i < state.word.length; i++) {
        var letter = state.word.charAt(i)
        if (!isGuessed(state, letter) && hidden.indexOf(letter) === -1) hidden.push(letter)
    }
    if (!hidden.length) return state

    var chosen = hidden[Math.floor(random() * hidden.length)]
    var next = guess(Object.assign({}, state, { helpsLeft: state.helpsLeft - 1 }), chosen)
    if (next.gameState === "playing") {
        next.message = "🔤 Here's a free letter: " + chosen + "!"
    }
    return next
}
