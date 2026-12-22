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
    property int helpsLeft: 2              // free "Show a letter" reveals per word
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

    onGameStateChanged: gallows.requestPaint()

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

    function toggle() {
        if (root.opened) root.close()
        else root.open()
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
        while (list.length > 1 && pick[0] === root.lastWord && guard < 12) {
            pick = list[Math.floor(Math.random() * list.length)]
            guard++
        }
        root.word = pick[0]
        root.hintText = pick[1]
        root.lastWord = pick[0]
        root.guessed = ""
        root.wrong = 0
        root.hintShown = false
        root.helpsLeft = 2
        root.gameState = "playing"
        root.message = "Tap or type a letter!"
        gallows.requestPaint()
        Qt.callLater(function() { keyItem.forceActiveFocus() })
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
                var pts = 10 + (root.maxWrong - root.wrong) * 3 + (root.hintShown ? 0 : 5)
                root.score += pts
                root.message = "🎉 Brilliant! The word is " + root.word + " (+" + pts + " ⭐)"
                gallows.requestPaint()
            } else {
                root.message = "Yes! There is a " + letter + "!"
            }
        } else {
            root.wrong += 1
            gallows.requestPaint()
            if (root.wrong >= root.maxWrong) {
                root.gameState = "lost"
                root.streak = 0
                root.message = "Good try! The word was " + root.word + ". Play another!"
                gallows.requestPaint()
            } else {
                root.message = "No " + letter + " — try another letter!"
            }
        }
    }

    function showHint() {
        if (root.gameState !== "playing" || root.hintShown) return
        root.hintShown = true
    }

    function revealOneLetter() {
        if (root.gameState !== "playing" || root.helpsLeft <= 0) return
        var hidden = []
        for (var i = 0; i < root.word.length; i++) {
            var c = root.word.charAt(i)
            if (!root.isGuessed(c) && hidden.indexOf(c) === -1) hidden.push(c)
        }
        if (hidden.length === 0) return
        var chosen = hidden[Math.floor(Math.random() * hidden.length)]
        root.helpsLeft -= 1
        root.guess(chosen)
        if (root.gameState === "playing") {
            root.message = "🔤 Here's a free letter: " + chosen + "!"
        }
    }

    KeyboardPanel {
        id: panel
        anchorItem: root.anchorItem
        owner: root.hostWidget || root
        bar: root.bar
        open: root.opened
        focusTarget: keyItem
        contentWidth: panel.fittedContentWidth(Style.space(690))
        contentHeight: panel.fittedContentHeight(Math.min(contentColumn.implicitHeight, Style.space(800)))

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
                        text: "⭐ " + root.score + "   🔥 " + root.streak + "   🏆 " + root.bestStreak
                        color: root.ftClaret
                        font.family: root.ftSerif
                        font.pixelSize: Style.space(17)
                        font.bold: true
                    }
                }

                Rectangle { width: parent.width; height: 2; color: root.ftClaret }

                // Subject picker (6 subjects + All Mix)
                Flow {
                    width: parent.width
                    spacing: Style.space(6)

                    Repeater {
                        model: Words.allPickerSubjects()
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool selected: root.subjectId === modelData.id
                            radius: Style.space(16)
                            color: selected ? root.ftTeal
                                : subjArea.containsMouse ? "#f5e8da" : root.ftCard
                            border.width: 1
                            border.color: selected ? root.ftTeal : root.ftRule
                            implicitWidth: subjectLabel.implicitWidth + Style.space(20)
                            implicitHeight: Style.space(36)
                            scale: subjArea.pressed ? 0.96 : 1.0
                            Behavior on scale { NumberAnimation { duration: 80 } }

                            PlainText {
                                id: subjectLabel
                                anchors.centerIn: parent
                                text: modelData.icon + " " + modelData.label
                                color: selected ? "#ffffff" : root.ftInk
                                font.pixelSize: Style.space(15)
                                font.bold: selected
                            }

                            MouseArea {
                                id: subjArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.setSubject(modelData.id)
                            }
                        }
                    }
                }

                // Level picker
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
                            color: selected ? root.ftClaret
                                : lvlArea.containsMouse ? "#f5e8da" : root.ftCard
                            border.width: 1
                            border.color: selected ? root.ftClaret : root.ftRule
                            implicitWidth: levelLabel.implicitWidth + Style.space(20)
                            implicitHeight: Style.space(34)
                            scale: lvlArea.pressed ? 0.96 : 1.0
                            Behavior on scale { NumberAnimation { duration: 80 } }

                            PlainText {
                                id: levelLabel
                                anchors.centerIn: parent
                                text: modelData.label
                                color: selected ? "#ffffff" : root.ftInk
                                font.pixelSize: Style.space(14)
                                font.bold: selected
                            }

                            MouseArea {
                                id: lvlArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.setLevel(modelData.id)
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }
                }

                // Picture + word
                RowLayout {
                    width: parent.width
                    spacing: Style.space(14)

                    Rectangle {
                        Layout.preferredWidth: Style.space(250)
                        Layout.preferredHeight: Style.space(240)
                        radius: Style.space(14)
                        color: "#dff0f4"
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
                                if (w <= 0 || h <= 0) return

                                // Virtual coordinate space (234x224) for crisp HiDPI scaling
                                ctx.save()
                                ctx.scale(w / 234.0, h / 224.0)
                                var vw = 234
                                var vh = 224

                                // Sky gradient
                                var sky = ctx.createLinearGradient(0, 0, 0, vh)
                                sky.addColorStop(0, "#cdebf2")
                                sky.addColorStop(1, "#fdf3e3")
                                ctx.fillStyle = sky
                                ctx.fillRect(0, 0, vw, vh)

                                // Sun with soft glow
                                ctx.fillStyle = "rgba(246, 196, 83, 0.35)"
                                ctx.beginPath()
                                ctx.arc(vw - 32, 32, 26, 0, Math.PI * 2)
                                ctx.fill()
                                ctx.fillStyle = "#f6c453"
                                ctx.beginPath()
                                ctx.arc(vw - 32, 32, 18, 0, Math.PI * 2)
                                ctx.fill()

                                // Clouds
                                ctx.fillStyle = "rgba(255, 255, 255, 0.9)"
                                function cloud(x, y, s) {
                                    ctx.beginPath()
                                    ctx.arc(x, y, 13 * s, 0, Math.PI * 2)
                                    ctx.arc(x + 15 * s, y - 5 * s, 16 * s, 0, Math.PI * 2)
                                    ctx.arc(x + 32 * s, y, 12 * s, 0, Math.PI * 2)
                                    ctx.fill()
                                }
                                cloud(24, 34, 0.9)
                                cloud(vw - 110, 56, 0.7)

                                // Rolling grass hill
                                ctx.fillStyle = "#7fb069"
                                ctx.beginPath()
                                ctx.ellipse(vw / 2, vh + 24, vw * 0.65, 50, 0, 0, Math.PI * 2)
                                ctx.fill()

                                var wrong = root.wrong
                                var ink = "#33302e"
                                var wood = "#8a5a33"
                                ctx.lineCap = "round"
                                ctx.lineJoin = "round"

                                var baseY = vh - 24
                                var postX = 50
                                var beamY = 30
                                var ropeX = 148

                                // 1 base, 2 post, 3 beam+brace, 4 rope,
                                // 5 head, 6 body, 7 arms, 8 legs
                                if (wrong >= 1) {
                                    ctx.strokeStyle = wood
                                    ctx.lineWidth = 9
                                    ctx.beginPath()
                                    ctx.moveTo(18, baseY)
                                    ctx.lineTo(116, baseY)
                                    ctx.stroke()
                                }
                                if (wrong >= 2) {
                                    ctx.strokeStyle = wood
                                    ctx.lineWidth = 9
                                    ctx.beginPath()
                                    ctx.moveTo(postX, baseY)
                                    ctx.lineTo(postX, beamY)
                                    ctx.stroke()
                                }
                                if (wrong >= 3) {
                                    ctx.strokeStyle = wood
                                    ctx.lineWidth = 9
                                    ctx.beginPath()
                                    ctx.moveTo(postX - 6, beamY)
                                    ctx.lineTo(ropeX + 14, beamY)
                                    ctx.stroke()
                                    ctx.lineWidth = 6
                                    ctx.beginPath()
                                    ctx.moveTo(postX, beamY + 40)
                                    ctx.lineTo(postX + 38, beamY)
                                    ctx.stroke()
                                }
                                if (wrong >= 4) {
                                    ctx.strokeStyle = "#b08968"
                                    ctx.lineWidth = 4
                                    ctx.beginPath()
                                    ctx.moveTo(ropeX, beamY)
                                    ctx.lineTo(ropeX, beamY + 26)
                                    ctx.stroke()
                                }

                                var headR = 20
                                var headY = beamY + 26 + headR
                                if (wrong >= 5) {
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
                                    ctx.arc(ropeX - 7, headY - 3, 2.5, 0, Math.PI * 2)
                                    ctx.arc(ropeX + 7, headY - 3, 2.5, 0, Math.PI * 2)
                                    ctx.fill()
                                    // mouth: cheerful smile while playing/won, gentle oops on lost
                                    ctx.strokeStyle = ink
                                    ctx.lineWidth = 2.6
                                    ctx.beginPath()
                                    if (root.gameState === "lost") {
                                        ctx.arc(ropeX, headY + 13, 7, Math.PI * 1.15, Math.PI * 1.85)
                                    } else {
                                        ctx.arc(ropeX, headY + 3, 8.5, Math.PI * 0.15, Math.PI * 0.85)
                                    }
                                    ctx.stroke()
                                    // rosy cheeks
                                    ctx.fillStyle = "rgba(240,128,128,0.55)"
                                    ctx.beginPath()
                                    ctx.arc(ropeX - 12, headY + 5, 4.2, 0, Math.PI * 2)
                                    ctx.arc(ropeX + 12, headY + 5, 4.2, 0, Math.PI * 2)
                                    ctx.fill()
                                }
                                var neckY = headY + headR
                                var hipY = neckY + 46
                                if (wrong >= 6) {
                                    ctx.strokeStyle = "#0d7680"
                                    ctx.lineWidth = 13
                                    ctx.beginPath()
                                    ctx.moveTo(ropeX, neckY + 2)
                                    ctx.lineTo(ropeX, hipY)
                                    ctx.stroke()
                                }
                                if (wrong >= 7) {
                                    ctx.strokeStyle = "#0d7680"
                                    ctx.lineWidth = 8
                                    ctx.beginPath()
                                    ctx.moveTo(ropeX, neckY + 13)
                                    ctx.lineTo(ropeX - 28, neckY - 8)
                                    ctx.moveTo(ropeX, neckY + 13)
                                    ctx.lineTo(ropeX + 28, neckY - 8)
                                    ctx.stroke()
                                    ctx.fillStyle = "#ffd9a0"
                                    ctx.beginPath()
                                    ctx.arc(ropeX - 30, neckY - 10, 5.5, 0, Math.PI * 2)
                                    ctx.arc(ropeX + 30, neckY - 10, 5.5, 0, Math.PI * 2)
                                    ctx.fill()
                                }
                                if (wrong >= 8) {
                                    ctx.strokeStyle = "#990f3d"
                                    ctx.lineWidth = 9
                                    ctx.beginPath()
                                    ctx.moveTo(ropeX, hipY)
                                    ctx.lineTo(ropeX - 18, hipY + 34)
                                    ctx.moveTo(ropeX, hipY)
                                    ctx.lineTo(ropeX + 18, hipY + 34)
                                    ctx.stroke()
                                    ctx.fillStyle = ink
                                    ctx.beginPath()
                                    ctx.ellipse(ropeX - 22, hipY + 38, 9, 4.5, 0, 0, Math.PI * 2)
                                    ctx.ellipse(ropeX + 22, hipY + 38, 9, 4.5, 0, 0, Math.PI * 2)
                                    ctx.fill()
                                }

                                // Win celebration stars + confetti!
                                if (root.gameState === "won") {
                                    var confetti = [
                                        [36, 130, "#990f3d"], [70, 96, "#0d7680"],
                                        [116, 150, "#f6c453"], [192, 92, "#990f3d"],
                                        [208, 154, "#0d7680"], [96, 54, "#e07a5f"]
                                    ]
                                    for (var i = 0; i < confetti.length; i++) {
                                        ctx.fillStyle = confetti[i][2]
                                        ctx.beginPath()
                                        ctx.arc(confetti[i][0], confetti[i][1], 4.5, 0, Math.PI * 2)
                                        ctx.fill()
                                    }
                                    ctx.fillStyle = "#f4b400"
                                    ctx.font = "bold 26px Georgia"
                                    ctx.fillText("★", 22, 90)
                                    ctx.fillText("★", vw - 50, 114)
                                    ctx.fillText("★", ropeX - 62, 68)
                                    ctx.fillText("★", ropeX + 38, 62)
                                }
                                ctx.restore()
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Style.space(8)

                        PlainText {
                            text: root.subject.icon + " " + root.subject.label
                                + "  ·  " + root.word.length + " letters"
                            color: root.ftMuted
                            font.pixelSize: Style.space(15)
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
                                    width: Style.space(38)
                                    height: Style.space(50)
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
                                        font.pixelSize: Style.space(28)
                                        font.bold: true
                                    }
                                }
                            }
                        }

                        // Persistent Hint Banner (stays visible after guessing letters!)
                        Rectangle {
                            Layout.fillWidth: true
                            visible: root.hintShown
                            radius: Style.space(8)
                            color: "#fdf0d5"
                            border.color: "#e6c98a"
                            border.width: 1
                            implicitHeight: hintBannerText.implicitHeight + Style.space(12)

                            PlainText {
                                id: hintBannerText
                                anchors.fill: parent
                                anchors.margins: Style.space(6)
                                wrapMode: Text.WordWrap
                                text: "💡 " + root.hintText
                                color: root.ftInk
                                font.family: root.ftSerif
                                font.italic: true
                                font.pixelSize: Style.space(15)
                            }
                        }

                        PlainText {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            text: root.message
                            color: root.gameState === "won" ? root.ftTeal
                                : root.gameState === "lost" ? root.ftClaret : root.ftInk
                            font.family: root.ftSerif
                            font.pixelSize: Style.space(18)
                            font.bold: true
                        }

                        PlainText {
                            text: "Tries left: "
                                + "♥".repeat(Math.max(0, root.maxWrong - root.wrong))
                                + "♡".repeat(Math.min(root.maxWrong, root.wrong))
                                + "  (" + (root.maxWrong - root.wrong) + "/" + root.maxWrong + ")"
                            color: root.wrong >= 6 ? root.ftClaret : root.ftMuted
                            font.pixelSize: Style.space(15)
                            font.bold: root.wrong >= 6
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: Style.space(8)

                            Rectangle {
                                radius: Style.space(14)
                                color: newBtnArea.containsMouse ? "#0a5d66" : root.ftTeal
                                implicitWidth: newWordLabel.implicitWidth + Style.space(24)
                                implicitHeight: Style.space(40)
                                scale: newBtnArea.pressed ? 0.96 : 1.0
                                Behavior on scale { NumberAnimation { duration: 80 } }
                                PlainText {
                                    id: newWordLabel
                                    anchors.centerIn: parent
                                    text: root.gameState === "playing" ? "🔀 New word" : "▶ Play again"
                                    color: "#ffffff"
                                    font.pixelSize: Style.space(16)
                                    font.bold: true
                                }
                                MouseArea {
                                    id: newBtnArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.newWord()
                                }
                            }

                            Rectangle {
                                radius: Style.space(14)
                                color: root.hintShown || root.gameState !== "playing"
                                    ? "#e8ddd2"
                                    : hintBtnArea.containsMouse ? "#f5e8da" : root.ftCard
                                border.width: 1
                                border.color: root.ftRule
                                implicitWidth: hintLabel.implicitWidth + Style.space(22)
                                implicitHeight: Style.space(40)
                                PlainText {
                                    id: hintLabel
                                    anchors.centerIn: parent
                                    text: "💡 Hint"
                                    color: root.hintShown || root.gameState !== "playing" ? root.ftMuted : root.ftInk
                                    font.pixelSize: Style.space(16)
                                    font.bold: true
                                }
                                MouseArea {
                                    id: hintBtnArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: (root.hintShown || root.gameState !== "playing") ? Qt.ArrowCursor : Qt.PointingHandCursor
                                    onClicked: root.showHint()
                                }
                            }

                            Rectangle {
                                radius: Style.space(14)
                                color: root.helpsLeft <= 0 || root.gameState !== "playing"
                                    ? "#e8ddd2"
                                    : helpBtnArea.containsMouse ? "#f5e8da" : root.ftCard
                                border.width: 1
                                border.color: root.ftRule
                                implicitWidth: helpLabel.implicitWidth + Style.space(22)
                                implicitHeight: Style.space(40)
                                PlainText {
                                    id: helpLabel
                                    anchors.centerIn: parent
                                    text: "🔤 Show letter (" + root.helpsLeft + ")"
                                    color: root.helpsLeft <= 0 || root.gameState !== "playing" ? root.ftMuted : root.ftInk
                                    font.pixelSize: Style.space(15)
                                    font.bold: true
                                }
                                MouseArea {
                                    id: helpBtnArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: (root.helpsLeft <= 0 || root.gameState !== "playing") ? Qt.ArrowCursor : Qt.PointingHandCursor
                                    onClicked: root.revealOneLetter()
                                }
                            }
                        }
                    }
                }

                Rectangle { width: parent.width; height: 1; color: root.ftRule }

                // Big tappable A-Z keyboard (keeps wrong letters legible with strikeout!)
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
                            height: Style.space(52)
                            radius: Style.space(10)
                            color: good ? root.ftTeal
                                : tried ? "#ebe0d6"
                                : keyArea.containsMouse ? "#f5e8da" : root.ftCard
                            border.width: 2
                            border.color: good ? root.ftTeal
                                : tried ? root.ftRule : root.ftTeal
                            opacity: tried && !good ? 0.52 : 1
                            scale: keyArea.pressed && !tried && root.gameState === "playing" ? 0.92 : 1.0
                            Behavior on scale { NumberAnimation { duration: 75 } }

                            PlainText {
                                anchors.centerIn: parent
                                text: letter
                                color: good ? "#ffffff"
                                    : tried ? root.ftClaret : root.ftInk
                                font.family: root.ftSerif
                                font.pixelSize: Style.space(25)
                                font.bold: true
                                font.strikeout: tried && !good
                            }

                            MouseArea {
                                id: keyArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: (!tried && root.gameState === "playing") ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: root.guess(letter)
                            }
                        }
                    }
                }

                PlainText {
                    width: parent.width
                    text: "Tap a letter, or type on the keyboard. Enter/Space plays again. Esc closes."
                    color: root.ftMuted
                    font.pixelSize: Style.space(13)
                }
            }
        }
    }
}
