import QtQuick

Item {
    id: card
    implicitWidth: 90
    implicitHeight: 120

    property int type: 0
    property bool hidden: false

    signal hoveredCard(var cardType)
    signal clickedCard(var cardType)

    MouseArea {
        id: hitBox
        anchors.fill: parent
        hoverEnabled: true
        enabled: !card.hidden
        cursorShape: Qt.PointingHandCursor

        onEntered: card.hoveredCard(card.type)
        onExited: card.hoveredCard(-1)
        onClicked: card.clickedCard(card.type)
    }

    readonly property var cardNames: [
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

    Image {
        id: illustration
        anchors.fill: parent
        fillMode: Image.PreserveAspectFit

        source: "../assets/cards/"
                + (card.hidden ? "verso" : card.cardNames[card.type])
                + ".png"
    }
}