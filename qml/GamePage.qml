import QtQuick
import QtQuick.Controls
import QtMultimedia
import QtQuick.Layouts

Page {
    id: gamepage
    width: 1050
    height: 720

    property int selectedCard: -1
    readonly property bool choosingTarget: selectedCard !== -1

    readonly property int winner: game.winner
    property int runningAnimations: 0

    property bool chargeActive: false
    property int chargeDirection: -1

    property bool moveInProgress: false
    property bool pendingTurn: false

    property bool celeriteActive: false

    function checkAnimations() {
        if (runningAnimations !== 0)
            return

        game.updateCounts()

        if (!moveInProgress)
            return

        // Deuxième déplacement de la charge
        if (chargeDirection !== -1 && game.winner === -1) {
            const direction = chargeDirection
            chargeDirection = -1

            game.move(direction)

            Qt.callLater(checkAnimations)
            return
        }

        // Tous les déplacements et animations sont terminés
        chargeDirection = -1
        moveInProgress = false

        if (game.myTurn) {
            if (celeriteActive && game.winner === -1) {
                celeriteActive = false
            } else {
                celeriteActive = false
                updateTurn()
            }
        } else {
            celeriteActive = false

            if (pendingTurn && game.winner === -1) {
                pendingTurn = false
                game.myTurn = true
            }
        }
    }

    onWinnerChanged: {
        if(game.winner === -1) {
            return
        }

        if(game.winner === 0) { // BANANA
            if(game.getFruit() === "banana") {
                popupIllustration.source = "../assets/game_UI/banana_win.png"
                popupTitle.text = "victoire"
                popupMessage.text = game.username + " remporte la partie !"
            } else {
                popupIllustration.source = "../assets/game_UI/orange_loose.png"
                popupTitle.text = "défaite"
                popupMessage.text = game.enemyUsername + " remporte la partie !"
            }
        } else {
            if(game.getFruit() === "orange") {
                popupIllustration.source = "../assets/game_UI/orange_win.png"
                popupTitle.text = "victoire"
                popupMessage.text = game.username + " remporte la partie !"
            } else {
                popupIllustration.source = "../assets/game_UI/banana_loose.png"
                popupTitle.text = "défaite"
                popupMessage.text = game.enemyUsername + " remporte la partie !"
            }
        }

        gameResultPopup.open()
    }

    onRunningAnimationsChanged: Qt.callLater(checkAnimations)

    background: Image {
        anchors.fill: parent
        source: "../assets/game_UI/background.png"
    }

    StackView.onActivated: {
        musicPlayerIntro.play()
    }

    StackView.onDeactivating: {
        musicPlayerIntro.stop()
        musicPlayerLoop.stop()
    }

    MediaPlayer {
        id: musicPlayerIntro
        source: "../assets/sounds/intro.wav"
        loops: 1
        audioOutput: AudioOutput {
            id: musicIntro
            volume: 50
        }

        onMediaStatusChanged: {
            if(mediaStatus === MediaPlayer.EndOfMedia) {
                musicPlayerLoop.play()
            }
        }
    }

    MediaPlayer {
        id: musicPlayerLoop
        source: "../assets/sounds/loop.wav"
        loops: MediaPlayer.Infinite
        audioOutput: AudioOutput {
            id: musicLoop
            volume: 50
        }
    }

    Text {
        id: username
        text: game.username
        x: game.getFruit() === "orange" ? 28 : 835
        y: 162
    }

    Text {
        id: enemyUsername
        text: game.enemyUsername
        x: game.getFruit() === "orange" ? 835 : 28
        y: 162
    }

    Text {
        id: orangeCount
        x: 193
        y: 26
        text: game.orangeCount
    }

    Text {
        id: bananaCount
        x: 852
        y: 26
        text: game.bananaCount
    }

    Repeater {
        id: cellRepeater
        model: game.boardModel

        delegate: Cell {
            readonly property int cellWidth: 44
            readonly property int cellHeight: 45
            readonly property int offsetX: 239
            readonly property int offsetY: -2
            x: offsetX + posX * cellWidth
            y: offsetY + posY * cellHeight
            z: posY + 1

            onCellStartAnimation: {
                runningAnimations++
            }
            onCellEndAnimation: {
                runningAnimations--
            }
            onClicked: function(x, y) {
                switch (gamepage.selectedCard) {
                case 5: // ENCLUME
                    if (game.useEnclume(x, y)) {
                        NetworkManager.enclume(x, y)
                        gamepage.cancelTarget()
                    }
                    break

                case 8: // PIEGE
                    if (game.usePiege(x, y)) {
                        NetworkManager.piege(x, y)
                        gamepage.cancelTarget()
                    }
                    break

                case 11: // VACHETTE
                    if (game.useVachette(x, y)) {
                        NetworkManager.vachette(x)
                        gamepage.cancelTarget()
                    }
                    break
                }
            }
        }
    }

    Repeater {
        id: pawnRepeater
        model: game.pawnModel

        delegate: Pawn {
            readonly property int cellWidth: 44
            readonly property int cellHeight: 45
            readonly property int offsetX: 239
            readonly property int offsetY: -2
            x: offsetX + visualX * cellWidth
            y: offsetY + visualY * cellHeight
            z: visualY + 10

            onPawnStartAnimation: {
                runningAnimations++
            }
            onPawnEndAnimation: {
                runningAnimations--
            }
            onClicked: function(x, y) {
                switch (gamepage.selectedCard) {
                case 3: // CONVERSION
                    if (game.useConversion(x, y)) {
                        NetworkManager.convert(x, y)
                        gamepage.cancelTarget()
                    }
                    break

                case 7: // PETRIFICATION
                    if (game.usePetrification(x, y)) {
                        NetworkManager.petrify(x, y)
                        gamepage.cancelTarget()
                    }
                    break

                case 10: // SOLO
                    if (game.useSolo(x, y)) {
                        NetworkManager.solo(x, y)
                        gamepage.cancelTarget()
                    }
                    break
                }
            }
        }
    }

    Arrows {
        id: arrows

        available: game.myTurn &&
                   runningAnimations === 0 &&
                   !moveInProgress &&
                   !choosingTarget &&
                   winner === -1

        onMove: function(direction) {
            if (!arrows.available)
                return

            startMove(direction)
            NetworkManager.move(direction)
        }
    }

    function startMove(direction) {
        moveInProgress = true

        if (chargeActive) {
            chargeDirection = direction
            chargeActive = false
        }

        game.move(direction)

        Qt.callLater(checkAnimations)
    }

    function updateTurn() {
        if (game.winner === -1) {
            NetworkManager.sendChangeTurn()
        } else {
            NetworkManager.declareWinner(game.winner)
        }
        game.myTurn = false
    }

    CardsView {
        id: cardsView
        x: posX
        y: posY
        property int showDescription: -1
        onHoveredCard: function(cardType) {
            cardsView.showDescription = cardType
        }
        onClickedCard: function(cardType) {
            if(selectedCard !== -1) {
                return
            }

            if(cardType === 0) { // CELERITE
                celeriteActive = true
                game.useCelerite()
                NetworkManager.celerite()
            } else if(cardType === 1) { // CHARGE
                chargeActive = true
                game.useCharge()
                NetworkManager.charge()
            } else if(cardType === 2) { // CONFISCATION
                game.useConfiscation()
                NetworkManager.confiscation()
            } else if(cardType === 4) { // DESORDRE
                game.useDesordre()
                NetworkManager.desordre()
            } else if(cardType === 6) { // ENTRACTE
                game.useEntracte()
                NetworkManager.entracte()
            } else if(cardType === 9) { // RENFORTS
                var coords = game.useRenforts()
                NetworkManager.renforts(coords)
            } else {
                chooseTarget(cardType)
            }
        }
    }

    function chooseTarget(cardType) {
        selectedCard = cardType
        game.setTargetCursor()
    }

    function cancelTarget() {
        selectedCard = -1
        game.resetCursor()
    }

    Shortcut {
        sequence: "Escape"
        enabled: gamepage.choosingTarget
        onActivated: gamepage.cancelTarget()
    }

    CardDescription {
        visible: cardsView.showDescription !== -1
        type: visible ? cardsView.showDescription : 0
    }

    Popup {
        id: gameResultPopup
        width: 666
        height: 336
        anchors.centerIn: parent
        modal: true
        closePolicy: Popup.NoAutoClose
        background: Image {
            source: "../assets/game_UI/popup.png"
        }
        RowLayout {
            anchors.fill: parent
            Rectangle {
                Layout.preferredWidth: 256
                Layout.preferredHeight: 256
                Layout.leftMargin: 20
                Layout.alignment: Qt.AlignVCenter

                color: Colors.darkGreen
                border.color: Colors.darkGreen
                border.width: 4

                Image {
                    id: popupIllustration
                    anchors.fill: parent
                    anchors.margins: 4
                    fillMode: Image.PreserveAspectFit
                }
            }
            ColumnLayout {
                spacing: 20
                Text {
                    id: popupTitle
                    text: ""
                    font.family: Fonts.chelaOne.font.family
                    font.pixelSize: 26
                    color: Colors.darkGreen
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    id: popupMessage
                    text: ""
                    font.family: Fonts.chelaOne.font.family
                    font.pixelSize: 18
                    color: Colors.darkGreen
                    Layout.alignment: Qt.AlignHCenter
                }

                Button {
                    id: button
                    hoverEnabled: true
                    Layout.alignment: Qt.AlignHCenter
                    text: "ok"
                    palette.buttonText: hovered ? Colors.orange : Colors.brown
                    font.family: Fonts.chelaOne.font.family
                    font.pixelSize: 20

                    background: Rectangle {
                        color: button.hovered ? Colors.brown : Colors.orange
                        radius: 8
                    }

                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }

                    onClicked: {
                        gameResultPopup.close()
                        gamepage.StackView.view.pop()
                    }
                }
            }
        }
    }

    Connections {
        target: NetworkManager
        function onChangeTurn() {
            if (moveInProgress || runningAnimations !== 0) {
                pendingTurn = true
            } else if (game.winner === -1) {
                game.myTurn = true
            }
        }

        function onMoveResponse(direction) {
            startMove(direction)
        }

        function onReceivedCelerite() {
            celeriteActive = true
            game.useCelerite()
        }

        function onReceivedCharge() {
            chargeActive = true
            game.useCharge()
        }

        function onReceivedConfiscation() {

        }

        function onReceivedConvert(location) {

        }

        function onReceivedDesordre() {

        }

        function onReceivedEnclume(location) {

        }

        function onReceivedEntracte() {

        }

        function onReceivedPetrification(location) {
            console.log("petrify" + location[0] + ", " + location[1])
            game.usePetrification(location[0], location[1])
        }

        function onReceivedPiege(location) {

        }

        function onReceivedRenforts(coords) {

        }

        function onReceivedSolo(location) {

        }

        function onReceivedVachette(column) {

        }
    }

    Component.onCompleted: {
        console.log("myTurn :", game.myTurn)
        console.log("runningAnimations :", runningAnimations)
        console.log("winner :", winner)
    }
}
