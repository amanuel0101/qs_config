import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland

RowLayout {
    spacing: 6

    Repeater {
        model: 9

        Rectangle {
            id:ws_button
            required property int index

            property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1)
            property bool is_active: Hyprland.focusedWorkspace?.id === (index + 1)

            implicitWidth: lable.implicitWidth + 14
            implicitHeight: 22
            radius: 6

            color: is_active ? '#361d1d' : (ws ? '#210f0f' : "transparent")

            Behavior on color {
                ColorAnimation { duration: 0 }
            }

            Text {
                id: lable
                text: ws_button.index + 1
                anchors.centerIn: parent
                color: ws_button.is_active ? '#d13d3d' : (ws_button.ws ? "#f5e2c5" : '#5a473e')

                font {
                    family: "SF Mono"
                    pixelSize: 14
                    weight: is_active ? 600 : 400
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: Hyprland.dispatch("workspace " + (parent.index + 1))
            }
        }
    }
}
