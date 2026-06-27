import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland


PanelWindow {
    id: panel
    anchors {
        top: true
    }

    property bool lock: true

    implicitHeight: 34
    implicitWidth: screen.width
    color: "transparent"

    exclusionMode: ExclusionMode.Normal
    margins.top: (lock || mouse.containsMouse) ? 0 : -(height-5)

    Behavior on margins.top {
        NumberAnimation {
            duration: 50
        }
    }

    Binding {
        target: panel.WlrLayershell
        property: "exclusiveZone"
        value: panel.lock ? (panel.height) : 0
        when: panel.WlrLayershell != null
    }

    MouseArea {
        anchors.fill: parent
        id: mouse
        onClicked: panel.lock = !panel.lock
        hoverEnabled: true
    }
    Rectangle {
        anchors.fill: parent
        color: "#040e0d"
        RowLayout {
            anchors {
                fill: parent
                leftMargin: 14
                rightMargin: 14
            }

            // workspaces
            Workspaces {}

            Item {Layout.fillWidth: true}

            // clock
            Clock {}

            RowLayout {
                spacing: 20
                // network
                Network {}
                
                // volume
                Volume {}

                // battery
                Battery{}
            }
        }
    }
}
