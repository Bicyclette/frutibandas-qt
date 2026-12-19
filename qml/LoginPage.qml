import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtWebSockets

Page {
    id: loginPage
    width: 1050
    height: 720
    visible: true

    Item {
        id: background
        anchors.fill: parent

        Image {
            anchors.centerIn: background
            source: "../assets/game_UI/rays.png"
        }

        Image {
            anchors.bottom: background.bottom
            source: "../assets/game_UI/board.png"
        }

        Image {
            x: 72
            y: 275
            source: "../assets/game_UI/fruits.png"
        }

        Image {
            x: 91
            y: 93
            source: "../assets/game_UI/titre.png"
        }
    }

    function login() {
        if (!NetworkManager.connected) {
            console.log("Erreur: pas de connection au serveur.")
            return
        }

        if(pseudoInput.acceptableInput && passwordInput.acceptableInput) {
            let pseudo = pseudoInput.text
            let password = passwordInput.text
            NetworkManager.login(pseudo, password)
        }
    }

    Connections {
        target: NetworkManager
        function onLoginResponse(success, message) {
            if(success) {
                game.username = pseudoInput.text
                loginPage.StackView.view.push("HomePage.qml")
            } else {
                popupTitle.text = "Oups"
                popupMessage.text = message
                serverResponsePopup.open()
            }
        }
    }

    Rectangle {
        x: 651
        y: 180
        width: 360
        height: 360
        radius: 25
        color: Colors.lightGreen
        border.width: 5
        border.color: Colors.darkGreen

        ColumnLayout {
            anchors.fill: parent
            spacing: 20

            Column {
                spacing: 30
                Layout.alignment: Qt.AlignHCenter
                RowLayout {
                    Column {
                        Text {
                            text: "pseudo :"
                            font.family: Fonts.chelaOne.font.family
                            font.pixelSize: 20
                            color: Colors.darkGreen
                        }
                        CustomTextField {
                            id: pseudoInput
                            validator: RegularExpressionValidator {
                                regularExpression: /^[a-zA-Z0-9_]{1,32}$/
                            }
                        }
                    }
                }
                RowLayout {
                    Column {
                        Text {
                            text: "mot de passe :"
                            font.family: Fonts.chelaOne.font.family
                            font.pixelSize: 20
                            color: Colors.darkGreen
                        }
                        CustomTextField {
                            id: passwordInput
                            echoMode: TextInput.Password
                            font.pixelSize: 12
                            validator: RegularExpressionValidator {
                                regularExpression: /^[a-zA-Z0-9_]{7,32}$/
                            }
                        }
                    }
                }
            }

            Button {
                id: connectionButton
                hoverEnabled: true
                Layout.alignment: Qt.AlignHCenter
                text: "ok"
                palette.buttonText: hovered ? Colors.orange : Colors.brown
                font.family: Fonts.chelaOne.font.family
                font.pixelSize: 20

                background: Rectangle {
                    color: connectionButton.hovered ? Colors.brown : Colors.orange
                    radius: 8
                }

                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }

                onClicked: {
                    NetworkManager.login(pseudoInput.text, passwordInput.text)
                }
            }

            Text {
                text: "créer un compte"
                Layout.alignment: Qt.AlignHCenter
                font.family: Fonts.verdana.font.family
                font.pixelSize: 18
                color: hoverCreateAcc.hovered ? Colors.white : Colors.yellow
                font.underline: hoverCreateAcc.hovered
                HoverHandler {
                    id: hoverCreateAcc
                    cursorShape: Qt.PointingHandCursor
                }
                TapHandler {
                    onTapped: {
                        loginPage.StackView.view.push("RegisterPage.qml")
                    }
                }
            }
        }
    }

    Popup {
        id: serverResponsePopup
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
            Image {
                id: popupIllustration
                source: "../assets/game_UI/server_invalid_response.png"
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
                        color: connectionButton.hovered ? Colors.brown : Colors.orange
                        radius: 8
                    }

                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }

                    onClicked: serverResponsePopup.close()
                }
            }
        }
    }
}
