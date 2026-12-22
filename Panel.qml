import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Words.js" as Words

Panel {
    id: root
    moduleName: "io.github.sumoward.kids-hangman"
    manageIpc: false

    // Financial Times look and feel (Brian, 2026-12-17), kept kid-friendly:
    // salmon paper, ink, claret/teal, serif display, big tappable letters.
    readonly property color ftPaper: "#fff1e5"
    readonly property color ftCard: "#fff7ef"
    readonly property color ftInk: "#33302e"
    readonly property color ftMuted: "#66605c"
    readonly property color ftClaret: "#990f3d"
    readonly property color ftTeal: "#0d7680"
    readonly property color ftRule: "#ccc1b7"
    readonly property string ftSerif: "Georgia"

    property var anchorItem: null
    property var hostWidget: null

    // Game state
    property string subjectId: "animals"
    property string level: "easy"          // "easy" | "harder"
    property string word: ""
    property string hintText: ""
    property bool hintShown: false
    property string guessed: ""            // letters tried, e.g. "AEIOU"
    property int wrong: 0
    readonly property int maxWrong: 8
    property string gameState: "playing"   // "playing" | "won" | "lost"
    property string message: ""
    property int score: 0
    property int streak: 0
    property int bestStreak: 0
    property string lastWord: ""
    property bool started: false

    readonly property var subject: Words.subjectById(root.subjectId)
    readonly property string alphabet: "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

    function open() {
        root.controller.show()
        Qt.callLater(function() { keyItem.forceActiveFocus() })
        if (!root.started) {
            root.started = true
            if (root.settings) {
                if (root.settings.level === "harder") root.level = "harder"
                if (root.settings.subject) root.subjectId = String(root.settings.subject)
            }
            root.newWord()
        }
    }

    function close() {
        root.controller.hide()
    }

    function switchPanel(direction) {
        if (root.bar && typeof root.bar.switchPanelFrom === "function") {
            return root.bar.switchPanelFrom(root.hostWidget || root, direction)
        }
        return false
    }

    function newWord() {
        var list = Words.wordsFor(root.subjectId, root.level)
        var pick = list[Math.floor(Math.random() * list.length)]
        var guard = 0
        while (list.length > 1 && pick[0] === root.lastWord && guard < 10) {
            pick = list[Math.floor(Math.random() * list.length)]
            guard++
        }
        root.word = pick[0]
        root.hintText = pick[1]
        root.lastWord = pick[0]
        root.guessed = ""
        root.wrong = 0
        root.hintShown = false
        root.gameState = "playing"
        root.message = "Guess a letter!"
        gallows.requestPaint()
    }

    function setSubject(id) {
        root.subjectId = id
        root.newWord()
    }

    function setLevel(next) {
        root.level = next
        root.newWord()
    }

    function isGuessed(letter) {
        return root.guessed.indexOf(letter) !== -1
    }

    function isCorrect(letter) {
        return root.word.indexOf(letter) !== -1
    }

    function allRevealed() {
        for (var i = 0; i < root.word.length; i++) {
            if (!root.isGuessed(root.word.charAt(i))) return false
        }
        return root.word.length > 0
    }

    function guess(letter) {
        if (root.gameState !== "playing") return
        letter = String(letter).toUpperCase()
        if (letter.length !== 1 || root.alphabet.indexOf(letter) === -1) return
        if (root.isGuessed(letter)) return
        root.guessed += letter
        if (root.isCorrect(letter)) {
            if (root.allRevealed()) {
                root.gameState = "won"
                root.streak += 1
                if (root.streak > root.bestStreak) root.bestStreak = root.streak
                root.score += 10 + (root.maxWrong - root.wrong) * 2
                root.message = "🎉 You got it! The word is " + root.word + "!"
            } else {
                root.message = "Yes! There is a " + letter + "!"
            }
        } else {
            root.wrong += 1
            gallows.requestPaint()
            if (root.wrong >= root.maxWrong) {
                root.gameState = "lost"
                root.streak = 0
                root.message = "Oh no! The word was " + root.word + ". Try another one!"
            } else {
                root.message = "No " + letter + " — try again!"
            }
        }
    }

    function showHint() {
        if (root.gameState !== "playing" || root.hintShown) return
        root.hintShown = true
        root.message = "💡 " + root.hintText
    }

    KeyboardPanel {
        id: panel
        anchorItem: root.anchorItem
        owner: root.hostWidget || root
        bar: root.bar
        open: root.opened
        focusTarget: keyItem
        contentWidth: panel.fittedContentWidth(Style.space(660))
        contentHeight: panel.fittedContentHeight(Math.min(contentColumn.implicitHeight, Style.space(760)))

        PanelKeyCatcher {
            id: keyCatcher
            anchors.fill: parent
            // Blocked: PanelKeyCatcher would swallow h/j/k/l/x as navigation,
            // so keyItem below handles every key itself (letters, Esc, Tab).
            blocked: true

            Item {
                id: keyItem
                width: 1
                height: 1
                focus: true
                Keys.onPressed: function(event) {
                    if (event.key === Qt.Key_Escape) {
                        root.close()
                        event.accepted = true
                        return
                    }
                    if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
                        root.switchPanel((event.modifiers & Qt.ShiftModifier)
                            || event.key === Qt.Key_Backtab ? -1 : 1)
                        event.accepted = true
                        return
                    }
                    if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return
                    var text = event.text ? String(event.text).toUpperCase() : ""
                    if (text.length === 1 && root.alphabet.indexOf(text) !== -1) {
                        root.guess(text)
                        event.accepted = true
                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                        if (root.gameState !== "playing") {
                            root.newWord()
                            event.accepted = true
                        }
                    }
                }
            }

            Rectangle {
                anchors.fill: parent
                color: root.ftPaper
                border.color: root.ftRule
                border.width: 1
                z: -1
            }

            Column {
                id: contentColumn
                width: parent.width
                spacing: Style.space(10)

                // Header
                RowLayout {
                    width: parent.width
                    spacing: Style.space(8)

                    PlainText {
                        text: "🎈 Kids Hangman"
                        color: root.ftInk
                        font.family: root.ftSerif
                        font.pixelSize: Style.space(26)
                        font.bold: true
                        Layout.fillWidth: true
                    }

                    PlainText {
                        text: "⭐ " + root.score + "   🔥 " + root.streak
                        color: root.ftClaret
                        font.family: root.ftSerif
                        font.pixelSize: Style.space(18)
                        font.bold: true
                    }
                }

                Rectangle { width: parent.width; height: 2; color: root.ftClaret }

                // Subject picker
                Flow {
                    width: parent.width
                    spacing: Style.space(6)

                    Repeater {
                        model: Words.subjects
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool selected: root.subjectId === modelData.id
                            radius: Style.space(16)
                            color: selected ? root.ftTeal : root.ftCard
                            border.width: 1
                            border.color: selected ? root.ftTeal : root.ftRule
                            implicitWidth: subjectLabel.implicitWidth + Style.space(22)
                            implicitHeight: Style.space(38)

                            PlainText {
                                id: subjectLabel
                                anchors.centerIn: parent
                                text: modelData.icon + " " + modelData.label
                                color: selected ? "#ffffff" : root.ftInk
                                font.pixelSize: Style.space(16)
                                font.bold: selected
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.setSubject(modelData.id)
                            }
                        }
                    }
                }

                // Level picker + score line
                RowLayout {
                    width: parent.width
                    spacing: Style.space(6)

                    Repeater {
                        model: [
                            { id: "easy", label: "🌱 Easy (Senior Infants)" },
                            { id: "harder", label: "🚀 Harder (1st Class+)" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool selected: root.level === modelData.id
                            radius: Style.space(16)
                            color: selected ? root.ftClaret : root.ftCard
                            border.width: 1
                            border.color: selected ? root.ftClaret : root.ftRule
                            implicitWidth: levelLabel.implicitWidth + Style.space(22)
                            implicitHeight: Style.space(36)

                            PlainText {
                                id: levelLabel
                                anchors.centerIn: parent
                                text: modelData.label
                                color: selected ? "#ffffff" : root.ftInk
                                font.pixelSize: Style.space(15)
                                font.bold: selected
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.setLevel(modelData.id)
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    PlainText {
                        text: "Best streak: " + root.bestStreak
                        color: root.ftMuted
                        font.pixelSize: Style.space(14)
                    }
                }

                // Picture + word
                RowLayout {
                    width: parent.width
                    spacing: Style.space(14)

                    Rectangle {
                        Layout.preferredWidth: Style.space(250)
                        Layout.preferredHeight: Style.space(240)
                        radius: Style.space(14)
                        color: "#fdf3e3"
                        border.color: root.ftRule
                        border.width: 1

                        Canvas {
                            id: gallows
                            anchors.fill: parent
                            anchors.margins: Style.space(8)

                            onPaint: {
                                var ctx = getContext("2d")
                                var w = width
                                var h = height
                                ctx.clearRect(0, 0, w, h)

                                // Sky: sun and clouds
                                ctx.fillStyle = "#f6c453"
                                ctx.beginPath()
                                ctx.arc(w - 34, 34, 20, 0, Math.PI * 2)
                                ctx.fill()
                                ctx.fillStyle = "#ffffff"
                                function cloud(x, y, s) {
                                    ctx.beginPath()
                                    ctx.arc(x, y, 14 * s, 0, Math.PI * 2)
                                    ctx.arc(x + 16 * s, y - 6 * s, 17 * s, 0, Math.PI * 2)
                                    ctx.arc(x + 34 * s, y, 13 * s, 0, Math.PI * 2)
                                    ctx.fill()
                                }
                                cloud(28, 36, 0.9)
                                cloud(w - 110, 58, 0.7)

                                // Grass
                                ctx.fillStyle = "#7fb069"
                                ctx.beginPath()
                                ctx.ellipse(w / 2, h + 26, w * 0.62, 52, 0, 0, Math.PI * 2)
                                ctx.fill()

                                var wrong = root.wrong
                                var ink = "#33302e"
                                var wood = "#8a5a33"
                                ctx.lineCap = "round"
                                ctx.lineJoin = "round"

                                // Gallows builds piece by piece:
                                // 1 base, 2 post, 3 beam+brace, 4 rope,
                                // 5 head, 6 body, 7 arms, 8 legs
                                var baseY = h - 26
                                var postX = 52
                                var beamY = 34
                                var ropeX = 152

                                if (wrong >= 1) {           // base
                                    ctx.strokeStyle = wood
                                    ctx.lineWidth = 9
                                    ctx.beginPath()
                                    ctx.moveTo(18, baseY)
                                    ctx.lineTo(118, baseY)
                                    ctx.stroke()
                                }
                                if (wrong >= 2) {           // post
                                    ctx.strokeStyle = wood
                                    ctx.lineWidth = 9
                                    ctx.beginPath()
                                    ctx.moveTo(postX, baseY)
                                    ctx.lineTo(postX, beamY)
                                    ctx.stroke()
                                }
                                if (wrong >= 3) {           // beam + brace
                                    ctx.strokeStyle = wood
                                    ctx.lineWidth = 9
                                    ctx.beginPath()
                                    ctx.moveTo(postX - 6, beamY)
                                    ctx.lineTo(ropeX + 14, beamY)
                                    ctx.stroke()
                                    ctx.lineWidth = 6
                                    ctx.beginPath()
                                    ctx.moveTo(postX, beamY + 42)
                                    ctx.lineTo(postX + 40, beamY)
                                    ctx.stroke()
                                }
                                if (wrong >= 4) {           // rope
                                    ctx.strokeStyle = "#b08968"
                                    ctx.lineWidth = 4
                                    ctx.beginPath()
                                    ctx.moveTo(ropeX, beamY)
                                    ctx.lineTo(ropeX, beamY + 30)
                                    ctx.stroke()
                                }

                                // Friendly character
                                var headR = 21
                                var headY = beamY + 30 + headR
                                if (wrong >= 5) {           // head
                                    ctx.fillStyle = "#ffd9a0"
                                    ctx.strokeStyle = ink
                                    ctx.lineWidth = 3
                                    ctx.beginPath()
                                    ctx.arc(ropeX, headY, headR, 0, Math.PI * 2)
                                    ctx.fill()
                                    ctx.stroke()
                                    // eyes
                                    ctx.fillStyle = ink
                                    ctx.beginPath()
                                    ctx.arc(ropeX - 7, headY - 3, 2.6, 0, Math.PI * 2)
                                    ctx.arc(ropeX + 7, headY - 3, 2.6, 0, Math.PI * 2)
                                    ctx.fill()
                                    // smile (sad arc only when the game is lost)
                                    ctx.strokeStyle = ink
                                    ctx.lineWidth = 2.6
                                    ctx.beginPath()
                                    if (root.gameState === "lost") {
                                        ctx.arc(ropeX, headY + 15, 8, Math.PI * 1.15, Math.PI * 1.85)
                                    } else {
                                        ctx.arc(ropeX, headY + 4, 9, Math.PI * 0.15, Math.PI * 0.85)
                                    }
                                    ctx.stroke()
                                    // rosy cheeks
                                    ctx.fillStyle = "rgba(240,128,128,0.55)"
                                    ctx.beginPath()
                                    ctx.arc(ropeX - 13, headY + 6, 4.5, 0, Math.PI * 2)
                                    ctx.arc(ropeX + 13, headY + 6, 4.5, 0, Math.PI * 2)
                                    ctx.fill()
                                }
                                var neckY = headY + headR
                                var hipY = neckY + 52
                                if (wrong >= 6) {           // body (teal jumper)
                                    ctx.strokeStyle = "#0d7680"
                                    ctx.lineWidth = 13
                                    ctx.beginPath()
                                    ctx.moveTo(ropeX, neckY + 2)
                                    ctx.lineTo(ropeX, hipY)
                                    ctx.stroke()
                                }
                                if (wrong >= 7) {           // arms (waving up)
                                    ctx.strokeStyle = "#0d7680"
                                    ctx.lineWidth = 8
                                    ctx.beginPath()
                                    ctx.moveTo(ropeX, neckY + 14)
                                    ctx.lineTo(ropeX - 30, neckY - 8)
                                    ctx.moveTo(ropeX, neckY + 14)
                                    ctx.lineTo(ropeX + 30, neckY - 8)
                                    ctx.stroke()
                                    ctx.fillStyle = "#ffd9a0"
                                    ctx.beginPath()
                                    ctx.arc(ropeX - 32, neckY - 10, 6, 0, Math.PI * 2)
                                    ctx.arc(ropeX + 32, neckY - 10, 6, 0, Math.PI * 2)
                                    ctx.fill()
                                }
                                if (wrong >= 8) {           // legs + shoes
                                    ctx.strokeStyle = "#990f3d"
                                    ctx.lineWidth = 9
                                    ctx.beginPath()
                                    ctx.moveTo(ropeX, hipY)
                                    ctx.lineTo(ropeX - 20, hipY + 38)
                                    ctx.moveTo(ropeX, hipY)
                                    ctx.lineTo(ropeX + 20, hipY + 38)
                                    ctx.stroke()
                                    ctx.fillStyle = ink
                                    ctx.beginPath()
                                    ctx.ellipse(ropeX - 24, hipY + 42, 10, 5, 0, 0, Math.PI * 2)
                                    ctx.ellipse(ropeX + 24, hipY + 42, 10, 5, 0, 0, Math.PI * 2)
                                    ctx.fill()
                                }

                                // Win stars
                                if (root.gameState === "won") {
                                    ctx.fillStyle = "#f6c453"
                                    ctx.font = "bold 26px Georgia"
                                    ctx.fillText("★", 24, 92)
                                    ctx.fillText("★", w - 52, 112)
                                    ctx.fillText("★", ropeX - 62, 66)
                                    ctx.fillText("★", ropeX + 40, 60)
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Style.space(10)

                        PlainText {
                            text: root.subject.icon + " " + root.subject.label
                                + "  ·  " + root.word.length + " letters"
                            color: root.ftMuted
                            font.pixelSize: Style.space(16)
                            font.bold: true
                        }

                        // Word blanks
                        Flow {
                            Layout.fillWidth: true
                            spacing: Style.space(6)

                            Repeater {
                                model: root.word.length
                                delegate: Rectangle {
                                    required property int index
                                    readonly property string letter: root.word.charAt(index)
                                    readonly property bool shown: root.isGuessed(letter)
                                        || root.gameState === "lost"
                                    width: Style.space(40)
                                    height: Style.space(52)
                                    radius: Style.space(8)
                                    color: shown ? "#e6f2f2" : root.ftCard
                                    border.width: 2
                                    border.color: shown ? root.ftTeal : root.ftRule

                                    PlainText {
                                        anchors.centerIn: parent
                                        text: shown ? letter : ""
                                        color: root.gameState === "lost" && !root.isGuessed(letter)
                                            ? root.ftClaret : root.ftInk
                                        font.family: root.ftSerif
                                        font.pixelSize: Style.space(30)
                                        font.bold: true
                                    }
                                }
                            }
                        }

                        PlainText {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            text: root.message
                            color: root.gameState === "won" ? root.ftTeal
                                : root.gameState === "lost" ? root.ftClaret : root.ftInk
                            font.family: root.ftSerif
                            font.pixelSize: Style.space(19)
                            font.bold: true
                        }

                        PlainText {
                            text: "Wrong guesses: " + root.wrong + " of " + root.maxWrong
                                + "   " + "♥".repeat(Math.max(0, root.maxWrong - root.wrong))
                            color: root.ftMuted
                            font.pixelSize: Style.space(15)
                        }

                        RowLayout {
                            spacing: Style.space(8)

                            Rectangle {
                                radius: Style.space(14)
                                color: root.ftTeal
                                implicitWidth: newWordLabel.implicitWidth + Style.space(26)
                                implicitHeight: Style.space(42)
                                PlainText {
                                    id: newWordLabel
                                    anchors.centerIn: parent
                                    text: root.gameState === "playing" ? "🔀 New word" : "▶ Play again"
                                    color: "#ffffff"
                                    font.pixelSize: Style.space(17)
                                    font.bold: true
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: root.newWord()
                                }
                            }

                            Rectangle {
                                radius: Style.space(14)
                                color: root.hintShown || root.gameState !== "playing"
                                    ? "#e8ddd2" : root.ftCard
                                border.width: 1
                                border.color: root.ftRule
                                implicitWidth: hintLabel.implicitWidth + Style.space(26)
                                implicitHeight: Style.space(42)
                                PlainText {
                                    id: hintLabel
                                    anchors.centerIn: parent
                                    text: "💡 Hint"
                                    color: root.hintShown ? root.ftMuted : root.ftInk
                                    font.pixelSize: Style.space(17)
                                    font.bold: true
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: root.showHint()
                                }
                            }
                        }
                    }
                }

                Rectangle { width: parent.width; height: 1; color: root.ftRule }

                // Big tappable A-Z keyboard
                Flow {
                    width: parent.width
                    spacing: Style.space(6)

                    Repeater {
                        model: 26
                        delegate: Rectangle {
                            required property int index
                            readonly property string letter: root.alphabet.charAt(index)
                            readonly property bool tried: root.isGuessed(letter)
                            readonly property bool good: tried && root.isCorrect(letter)
                            width: Style.space(58)
                            height: Style.space(54)
                            radius: Style.space(10)
                            color: good ? root.ftTeal
                                : tried ? "#e8ddd2" : root.ftCard
                            border.width: 2
                            border.color: good ? root.ftTeal
                                : tried ? root.ftRule : root.ftTeal
                            opacity: tried && !good ? 0.55 : 1

                            PlainText {
                                anchors.centerIn: parent
                                text: tried && !good ? "✕" : letter
                                color: good ? "#ffffff"
                                    : tried ? root.ftClaret : root.ftInk
                                font.family: root.ftSerif
                                font.pixelSize: Style.space(26)
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.guess(letter)
                            }
                        }
                    }
                }

                PlainText {
                    width: parent.width
                    text: "Tap a letter, or type on the keyboard. Esc closes."
                    color: root.ftMuted
                    font.pixelSize: Style.space(13)
                }
            }
        }
    }
}
