import QtQuick
import "../js/Maths.js" as Maths

Item {
    id: root
    width: 611
    height: 150

    property bool inQueue: false
    property alias hovered: mouseArea.containsMouse

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: containMask.contains(Qt.point(mouseX, mouseY)) ? Qt.PointingHandCursor : Qt.ArrowCursor

        containmentMask: QtObject {
            id: containMask
            function contains(point: point): bool {
                // Rectangle central
                if (point.x >= 93 && point.x <= 455 &&
                        point.y >= 0 && point.y <= 150) {
                    return true
                }

                // Triangle gauche
                const a1 = new Maths.Point2D(0, 150)
                const b1 = new Maths.Point2D(93, 150)
                const c1 = new Maths.Point2D(93, 0)

                if (Maths.pointIsInTriangle(a1, b1, c1, new Maths.Point2D(point.x, point.y))) {
                    return true
                }

                // Triangle droit
                const a2 = new Maths.Point2D(455, 150)
                const b2 = new Maths.Point2D(611, 150)
                const c2 = new Maths.Point2D(455, 0)

                return Maths.pointIsInTriangle(a2, b2, c2, new Maths.Point2D(point.x, point.y))
            }
        }

        Connections {
            target: NetworkManager
            function onQueueingResponse(success) {
                if(success) {
                    root.inQueue = true
                }
            }
            function onStopQueueingResponse(success) {
                if(success) {
                    root.inQueue = false
                }
            }
            function onGameStart() {
                root.inQueue = false
            }
        }

        onClicked: {
            if(!root.inQueue) {
                NetworkManager.queueing()
            } else {
                NetworkManager.stopQueueing()
            }
        }
    }

    Image {
        id: background
        source: mouseArea.containsMouse ? "../assets/game_UI/bouton_play_hover.png" : "../assets/game_UI/bouton_play.png"
    }

    Text {
        id: txt
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -20
        text: root.inQueue ? "stop" : "play"
        font.family: Fonts.chelaOne.font.family
        font.pixelSize: 200
        color: mouseArea.containsMouse ? Colors.lightGrey : Colors.darkGreen

        transform: Rotation {
            origin.x: txt.width / 2 - 40
            origin.y: txt.height / 2
            angle: 65
            axis: Qt.vector3d(1, 0, 0)
            distanceToPlane: 500
        }
    }
}