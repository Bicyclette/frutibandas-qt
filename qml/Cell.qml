import QtQuick

Item {
    id: cell
    width: 256
    height: 256
    property bool dead: false
    visible: !dead
    required property int cellState
    required property int posX
    required property int posY
    required property int deleteIndex
    property bool initialized: false
    property int currentFrame: 0
    property int frameCount: 1
    property real duration: 0
    readonly property real dt: duration / frameCount
    readonly property int delete_dt: 200
    property string spritePath: "../assets/board/"
    property string animationName: "board"

    signal cellStartAnimation
    signal cellEndAnimation
    signal clicked(var x, var y)

    Item {
        id: frame
        clip: true
        anchors.fill: parent
        Image {
            id: spritesheet
            source: cell.spritePath + cell.animationName + ".png"
            x: cell.width * - cell.currentFrame
            y: 0
            cache: true
        }
    }

    Timer {
        id: timer
        interval: Math.max(1, Math.round(cell.dt))
        repeat: true
        running: false
        triggeredOnStart: false

        onTriggered: {
            if (cell.currentFrame < cell.frameCount - 1) {
                cell.currentFrame++
            } else {
                timer.stop()
                animationFinished()
            }
        }
    }

    Timer {
        id: delayDeath
        repeat: false
        running: false
        triggeredOnStart: false

        onTriggered: {
            timer.start()
        }
    }

    function playAnimation(name, duration, frameCount) {
        timer.stop()
        delayDeath.stop()

        cell.currentFrame = 0
        cell.duration = duration
        cell.frameCount = frameCount
        cell.animationName = name

        if (name === "dying") {
            cellStartAnimation()
            delayDeath.interval = cell.deleteIndex * cell.delete_dt
            delayDeath.start()
        }
    }

    function animationFinished() {
        if (animationName === "dying") {
            dead = true
            cellEndAnimation()
        }
    }

    Component.onCompleted: {
        initialized = true
    }

    function updateAnimation() {
        if (!initialized || dead) {
            return
        }

        if(cellState === 0 || cellState === 3) {
            if (animationName !== "board") {
                playAnimation("board", 1000, 1)
            }
        } else if(cellState === 1) {
            if (animationName !== "dying") {
                playAnimation("dying", 1500, 34)
            }
        } else if(cellState == 2) {
            if(animationName !== "armed") {
                playAnimation("armed", 1000, 1)
            }
        }
    }

    MouseArea {
        id: hitBox
        hoverEnabled: true
        anchors.fill: parent
        containmentMask: QtObject {
            id: containMask
            function contains(point: point): bool {
                return (point.x >= 105 && point.y >= 102 && point.x <= 149 && point.y <= 147)
            }
        }
        onClicked: {
            cell.clicked(posX, posY)
        }
    }

onCellStateChanged: Qt.callLater(updateAnimation)
}
