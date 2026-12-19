import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

ApplicationWindow {
    id: appWindow
    width: 1050
    height: 720
    minimumHeight: 720
    maximumHeight: 720
    minimumWidth: 1050
    maximumWidth: 1050
    title: qsTr("Frutibandas")
    visible: true

    StackView {
        id: stackView
        anchors.fill: parent
        initialItem: LoginPage {}

        pushEnter: Transition {
            PropertyAnimation {
                property: "opacity"
                from: 0
                to: 1
                duration: 250
            }
        }

        pushExit: Transition {
            PropertyAnimation {
                property: "opacity"
                from: 1
                to: 0
                duration: 250
            }
        }

        popEnter: Transition {
            PropertyAnimation {
                property: "opacity"
                from: 0
                to: 1
                duration: 250
            }
        }

        popExit: Transition {
            PropertyAnimation {
                property: "opacity"
                from: 1
                to: 0
                duration: 250
            }
        }
    }
}
