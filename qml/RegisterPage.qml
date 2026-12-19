import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtWebSockets

Page {
    id: registerPage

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
            x: -114
            y: 301
            source: "../assets/game_UI/create_account.png"
        }

        Image {
            x: 91
            y: 93
            source: "../assets/game_UI/titre.png"
        }
    }

    function registerAccount() {
        if (!NetworkManager.connected) {
            console.log("Erreur: pas de connection au serveur.")
            return
        }

        if (!pseudoInput.acceptableInput) {
            console.log("Erreur: pseudo invalide.")
            return
        }

        if (!passwordInput.acceptableInput) {
            console.log("Erreur: mot de passe invalide.")
            return
        }

        NetworkManager.registerAccount(pseudoInput.text, passwordInput.text)
    }

    Connections {
        target: NetworkManager
        function onCreateUserResponse(success, message) {
            popupMessage.text = message
            if(success) {
                popupTitle.text = "Création de compte réussie"
            } else {
                popupTitle.text = "Échec de création de compte"
            }
            serverResponsePopup.open()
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
                source: "../assets/game_UI/server_valid_response.png"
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
                            maximumLength: 32
                            validator: RegularExpressionValidator {
                                regularExpression: /^[a-zA-Z0-9_]{1,32}$/
                            }
                            ToolTip.visible: hovered || activeFocus
                            ToolTip.delay: 500
                            ToolTip.timeout: -1

                            ToolTip.text: "Le pseudo doit avoir :\n"
                                          + "• 1 à 32 caractères\n"
                                          + "• Lettres et chiffres autorisés\n"
                                          + "• Accents prohibés\n"
                                          + "• Underscore (_) autorisé\n"
                                          + "• Aucun espace"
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
                            maximumLength: 32
                            validator: RegularExpressionValidator {
                                regularExpression: /^[a-zA-Z0-9_]{7,32}$/
                            }
                            ToolTip.visible: hovered || activeFocus
                            ToolTip.delay: 500
                            ToolTip.timeout: -1

                            ToolTip.text: "Le mot de passe doit avoir :\n"
                                          + "• 7 à 32 caractères\n"
                                          + "• Lettres et chiffres autorisés\n"
                                          + "• Accents prohibés\n"
                                          + "• Underscore (_) autorisé\n"
                                          + "• Aucun espace"
                        }
                    }
                }
            }

            Button {
                id: connectionButton
                hoverEnabled: true
                Layout.alignment: Qt.AlignHCenter
                text: "créer mon compte"
                palette.buttonText: hovered ? Qt.rgba(0.992, 0.435, 0.024, 1) : Qt.rgba(0.314, 0.039, 0, 1)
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
                    registerAccount()
                }
            }

            Text {
                text: "retour à la page de connexion"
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
                        registerPage.StackView.view.pop()
                    }
                }
            }
        }
    }
}
