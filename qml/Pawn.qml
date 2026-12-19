import QtQuick

Item {
    id: pawn
    visible: !dead
    width: 256
    height: 256
    property bool dead: false
    required property int fruit
    required property bool converted
    required property int posX
    required property int posY
    required property int pawnState
    required property int waveIndex
    required property bool isPushed
    readonly property int waveDelay: 50 // ms
    property int visualX
    property int visualY
    property bool moving: false
    readonly property string fruitString: fruit === 0 ? "banana" : "orange"
    readonly property string hatColor: fruit === 0 ? (converted ? "red" : "green") : (converted ? "green" : "red")
    readonly property string spritePath: "../assets/pawns/" + fruitString + "/" + hatColor + "/"
    property bool initialized: false
    property int currentFrame: 0
    property int frameCount: 1
    property real duration: 0
    readonly property real dt: duration / frameCount
    property string animationName: "pawn"

    signal pawnStartAnimation
    signal pawnEndAnimation
    signal clicked(var x, var y)

    Item {
        id: frame
        clip: true
        anchors.fill: parent
        Image {
            id: spritesheet
            source: pawn.spritePath + pawn.animationName + ".png"
            x: pawn.width * - pawn.currentFrame
            y: 0
            cache: true
        }
    }

    Timer {
        id: timer
        interval: Math.max(1, Math.round(pawn.dt))
        repeat: true
        running: false
        triggeredOnStart: false

        onTriggered: {
            if (pawn.currentFrame < pawn.frameCount - 1) {
                pawn.currentFrame++
            } else {
                timer.stop()
                animationFinished()
            }
        }
    }

    Timer {
        id: waveTimer
        repeat: false
        running: false
        triggeredOnStart: false

        property string nextAnimationName: ""

        onTriggered: {
            pawn.animationName = nextAnimationName
            timer.start()
        }
    }

    function playAnimation(name, duration, frameCount, delay = 0) {
        timer.stop()
        waveTimer.stop()

        pawn.currentFrame = 0
        pawn.duration = duration
        pawn.frameCount = frameCount

        if (frameCount > 1) {
            pawnStartAnimation()
            if (delay > 0) {
                waveTimer.nextAnimationName = name
                waveTimer.interval = delay
                waveTimer.start()
            } else {
                pawn.animationName = name
                timer.start()
            }
        } else {
            pawn.animationName = name
        }
    }

    function animationFinished() {
        if (moving) {
            visualX = posX
            visualY = posY
            moving = false
            updateAnimation()
        } else if (animationName === "dying") {
            dead = true
        }
        pawnEndAnimation()
    }

    Component.onCompleted: {
        visualX = posX
        visualY = posY
        initialized = true
    }

    function updateAnimation() {
        if (!initialized || moving) {
            return
        }

        if (pawn.animationName === "dying") {
            return
        }

        const dx = posX - visualX
        const dy = posY - visualY

        // Le pion doit se déplacer
        if (dx !== 0 || dy !== 0) {
            moving = true
            const delay = waveIndex * waveDelay
            const prefix = isPushed ? "pushed_" : "move_"

            if (dx > 0) {
                playAnimation(prefix + "right", 500, 22, delay)
            } else if (dx < 0) {
                playAnimation(prefix + "left", 500, 22, delay)
            } else if (dy > 0) {
                playAnimation(prefix + "bottom", 500, 22, delay)
            } else if (dy < 0) {
                playAnimation(prefix + "top", 500, 22, delay)
            }
            return
        }

        // Le pion ne s'est pas déplacé
        if (pawnState === 1) {
            playAnimation("dying", 350, 14)
        } else if (pawnState === 2) {
            if (pawn.animationName !== "petrification") {
                if (fruit === 1)
                    playAnimation("petrification", 750, 13)
                else
                    playAnimation("petrification", 750, 17)
            }
        } else if (pawnState === 0 && pawn.animationName !== "pawn") {
            playAnimation("pawn", 0, 1)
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
            pawn.clicked(visualX, visualY)
        }
    }

    onPosXChanged: Qt.callLater(updateAnimation)
    onPosYChanged: Qt.callLater(updateAnimation)
    onPawnStateChanged: Qt.callLater(updateAnimation)
}
