import QtQuick
import "../js/Maths.js" as Maths

Item {
    id: arrow
    width: 105
    height: 105

    property bool initialized: false
    property bool available: false
    opacity: available ? 1.0 : 0.0
    Behavior on opacity {
        NumberAnimation {
            duration: 300
            easing.type: Easing.InOutQuad
        }
    }

    signal clicked()

    Image{
        id: sprite
        anchors.fill: parent
        source: hitBox.containsMouse ? "../assets/game_UI/arrow_hover.png" : "../assets/game_UI/arrow.png"
    }

    MouseArea {
        id: hitBox
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        containmentMask: QtObject {
            id: containMask
            function contains(point: point): bool {
                const cursorPoint = new Maths.Point2D(point.x, point.y)

                // Rectangle central
                if (point.x >= 14 && point.x <= 91 && point.y >= 41 && point.y <= 82) {
                    return true
                }

                // Triangle gauche
                const a1 = new Maths.Point2D(0, 51)
                const b1 = new Maths.Point2D(14, 58)
                const c1 = new Maths.Point2D(14, 41)
                if (Maths.pointIsInTriangle(a1, b1, c1, cursorPoint)) {
                    return true
                }

                // Triangle droit
                const a2 = new Maths.Point2D(91, 58)
                const b2 = new Maths.Point2D(104, 51)
                const c2 = new Maths.Point2D(91, 41)
                if (Maths.pointIsInTriangle(a2, b2, c2, cursorPoint)) {
                    return true
                }

                // Triangle top
                const a3 = new Maths.Point2D(14, 41)
                const b3 = new Maths.Point2D(91, 41)
                const c3 = new Maths.Point2D(52, 22)
                return Maths.pointIsInTriangle(a3, b3, c3, cursorPoint)
            }
        }
        enabled: arrow.available
        onClicked: arrow.clicked()
    }
}
