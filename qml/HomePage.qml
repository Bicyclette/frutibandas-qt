import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtMultimedia

Page {
    id: homePage
    width: 1050
    height: 720
    visible: true
    property real introFade: 1

    StackView.onActivated: {
        musicPlayerIntro.play()
        PlayButton.text
    }

    StackView.onDeactivating: {
        fadeInMusic.stop()
        musicPlayerIntro.stop()
        musicPlayerLoop.stop()
    }

    MediaPlayer {
        id: musicPlayerIntro
        source: "../assets/sounds/intro_home.wav"
        loops: 1
        audioOutput: AudioOutput {
            id: musicIntro
            volume: volumeSlider.value * homePage.introFade
        }

        onMediaStatusChanged: {
            if (mediaStatus === MediaPlayer.EndOfMedia && homePage.StackView.status === StackView.Active) {
                musicPlayerLoop.play()
            }
        }

        onPlaybackStateChanged: {
            if (playbackState === MediaPlayer.PlayingState) {
                fadeInMusic.start()
            }
        }
    }

    MediaPlayer {
        id: musicPlayerLoop
        source: "../assets/sounds/loop_home.wav"
        loops: MediaPlayer.Infinite
        audioOutput: AudioOutput {
            id: musicLoop
            volume: volumeSlider.value
        }
    }

    NumberAnimation {
        id: fadeInMusic
        target: homePage
        property: "introFade"
        from: 0
        to: 1
        duration: 500
        easing.type: Easing.InCubic
    }

    Item {
        id: background
        anchors.fill: parent

        Image {
            anchors.centerIn: background
            source: "../assets/game_UI/rays.png"
            RotationAnimator on rotation {
                id: raysAnimation
                from: 0
                to: 360
                duration: 60000
                loops: Animation.Infinite
                running: true
            }
        }

        Image {
            id: board
            source: "../assets/game_UI/background_home.png"
            anchors.fill: parent
        }

        Image {
            x: 91
            y: 93
            source: "../assets/game_UI/titre.png"
        }
    }

    PlayButton {
        x: 264
        y: 566
    }

    Connections {
        target: NetworkManager
        function onGameStart(board, turn, fruit, enemy_username, card1, card2, card3, ecard1, ecard2, ecard3) {
            game.reset()
            game.myTurn = turn
            game.setFruit(fruit)
            game.enemyUsername = enemy_username
            if(fruit === "banana") {
                game.addCard(0, card1)
                game.addCard(0, card2)
                game.addCard(0, card3)
                game.addCard(1, ecard1)
                game.addCard(1, ecard2)
                game.addCard(1, ecard3)
            } else {
                game.addCard(1, card1)
                game.addCard(1, card2)
                game.addCard(1, card3)
                game.addCard(0, ecard1)
                game.addCard(0, ecard2)
                game.addCard(0, ecard3)
            }
            if(game.loadBoard(board)) {
                homePage.StackView.view.push("GamePage.qml")
            } else {
                console.log("Erreur de chargement du plateau de jeu !")
            }
        }
    }

    RowLayout {
        id: menu
        anchors.top: parent.top
        anchors.topMargin: 20
        anchors.left: parent.left
        anchors.leftMargin: 290

        spacing: 10
        Button{
            id: help
            text: "aide"
            font.family: Fonts.chelaOne.font.family
            font.pixelSize: 24
            hoverEnabled: true
            palette.buttonText: hovered ? Colors.lightGreenOpaque : Colors.darkGreen
            background: Rectangle {
                color: help.hovered ? Colors.darkGreen : Colors.lightGreenOpaque
                radius: 8
                border.color: Colors.darkGreen
                border.width: 3
            }
            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }
            Layout.preferredWidth: 150
        }
        Button {
            id: stats
            text: "statistiques"
            font.family: Fonts.chelaOne.font.family
            font.pixelSize: 24
            hoverEnabled: true
            palette.buttonText: hovered ? Colors.lightGreenOpaque : Colors.darkGreen
            background: Rectangle {
                color: stats.hovered ? Colors.darkGreen : Colors.lightGreenOpaque
                radius: 8
                border.color: Colors.darkGreen
                border.width: 3
            }
            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }
            Layout.preferredWidth: 150
        }
        RowLayout {
            spacing: 15

            Text {
                text: "Volume"
                font.family: Fonts.chelaOne.font.family
                font.pixelSize: 24
                color: Colors.darkGreen
            }

            Slider {
                id: volumeSlider
                from: 0
                to: 1
                value: 1
                stepSize: 0.01
                Layout.preferredWidth: 100
                hoverEnabled: true
                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }
                handle : Rectangle {
                    x: volumeSlider.leftPadding
                       + volumeSlider.visualPosition
                       * (volumeSlider.availableWidth - width)

                    y: volumeSlider.topPadding
                       + volumeSlider.availableHeight / 2 - height / 2
                    width: 22
                    height: 22
                    radius: 11

                    color: volumeSlider.pressed
                           ? Colors.lightGreenOpaque
                           : Colors.darkGreen

                    border.color: Colors.darkGreen
                    border.width: 3
                }
            }

            Text {
                text: Math.round(volumeSlider.value * 100) + "%"
                font.family: Fonts.chelaOne.font.family
                font.pixelSize: 20
                color: Colors.darkGreen
            }
        }
    }
}
