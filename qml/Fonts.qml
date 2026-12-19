pragma Singleton

import QtQuick

QtObject {
    readonly property FontLoader verdana: FontLoader {
        source: "../assets/fonts/39_verdana.ttf"
    }

    readonly property FontLoader matcha: FontLoader {
        source: "../assets/fonts/MatchaWorld.ttf"
    }

    readonly property FontLoader chelaOne: FontLoader {
        source: "../assets/fonts/ChelaOne-Regular.ttf"
    }
}