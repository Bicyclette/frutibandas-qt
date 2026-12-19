import QtQuick
import QtQuick.Controls

TextField {
    id: root
    FontLoader {
        id: chelaOne
        source: "../assets/fonts/ChelaOne-Regular.ttf"
    }
    width: 200
    height: 40
    color: Qt.rgba(0.027,0.231,0.043,1)
    font.family: chelaOne.font.family
    font.pixelSize: 20
    background : Rectangle {
        color: Qt.rgba(1, 1, 1, 1)
        radius: 8
        border.width: 2
        border.color: root.activeFocus ? Qt.rgba(0.992, 0.435, 0.024, 1) : Qt.rgba(0.26, 0.66, 0.13, 0.75)
    }
}