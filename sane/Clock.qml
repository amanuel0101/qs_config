import Quickshell
import QtQuick

Text {
    anchors.centerIn: parent
    text: Qt.formatDateTime(clock.date, "ddd, MMM d • hh:mm AP")
    // text: Qt.formatDateTime(clock.date, "hh:mm AP")
    color: '#d13d3d'

    font {
        family: "SF Mono"
        pixelSize: 15
        letterSpacing: -0.5
        weight: 600
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

}
