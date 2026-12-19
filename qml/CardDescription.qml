import QtQuick

Item {
    id: cardDescription
    x: 240
    y: 561
    width: 570
    height: 151
    property int type: 0
    readonly property var names: [
        "celerite",
        "charge",
        "confiscation",
        "conversion",
        "desordre",
        "enclume",
        "entracte",
        "petrification",
        "piege",
        "renforts",
        "solo",
        "vachette"
    ]

    readonly property var desc: [
        "Seconde vague\nVous pouvez jouer une seconde fois à ce tour.",
        "Charge\nVotre prochain mouvement sera doublé.",
        "Confiscation !\nSi votre adversaire joue une carte au prochain tour, annulez\nson effet et récupérez la carte.",
        "Conversion\nLe fruit choisi change d'équipe.",
        "Désordre dans les rangs\nLe prochain mouvement de votre adversaire sera inversé.",
        "Enclume\nL'enclume détruit la case ciblée du tableau.\nSi l'enclume rencontre un obstacle celui-ci est également\ndétruit.",
        "Entracte\nVous ne jouez pas ce tour-ci.",
        "Pétrification\nLe fruit ciblé se transforme en pierre.",
        "Piège\nPosez un piège sur une case libre du plateau, le piège se\ndéclenchera dès qu'un fruit se déplacera dessus et la case sera détruite.",
        "Renforts\nPlace au hasard jusqu'à 3 fruits alliés supplémentaires sur le\nplateau.",
        "Solo\nSeul le fruit ciblé se déplacera lors de votre\nmouvement.",
        "Vachette\nUne meuhmeuh apparaît en haut du plateau et fait voler tous\nles fruits de la colonne choisie."
    ]

    Image {
        anchors.fill: parent
        fillMode: Image.PreserveAspectFit
        source: "../assets/game_UI/chat.png"
    }

    Row {
        x: 11
        y: 11
        spacing: 20
        Image {
            id: illustration
            width: 94
            height: 125
            fillMode: Image.PreserveAspectFit
            source: "../assets/cards/"
                    + cardDescription.names[cardDescription.type]
            + ".png"
        }

        Column {
            width: cardDescription.width - 11 - illustration.width - parent.spacing
            anchors.verticalCenter: illustration.verticalCenter
            spacing: 10

            Text {
                text: cardDescription.desc[cardDescription.type].split("\n")[0]
                font.family: Fonts.chelaOne.font.family
                font.bold: true
                font.pixelSize: 24
                color: Colors.darkGreen
            }

            Text {
                width: parent.width
                text: cardDescription.desc[cardDescription.type].split("\n").slice(1).join(" ")
                font.family: Fonts.chelaOne.font.family
                font.pixelSize: 16
                color: Colors.darkGreen
                wrapMode: Text.WordWrap
            }
        }
    }
}
