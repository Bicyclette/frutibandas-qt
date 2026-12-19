import QtQuick

Item {
    id: arrows
    width: 1050
    height: 720

    property bool available: false
    signal move(var direction)

    Arrow {
        id: moveTop
        x: 472
        y: -11
        available: arrows.available
        rotation: 0
        onClicked: move(0)
    }

    Arrow {
        id: moveBottom
        x: 472
        y: 469
        available: arrows.available
        rotation: 180
        onClicked: move(1)
    }

    Arrow {
        id: moveRight
        x: 718
        y: 234
        available: arrows.available
        rotation: 90
        onClicked: move(2)
    }

    Arrow {
        id: moveLeft
        x: 218
        y: 234
        available: arrows.available
        rotation: 270
        onClicked: move(3)
    }
}