import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// 1. The root item stretches to fit the loader boundaries
Item {
    id: rootContainer
    anchors.fill: parent

    // 2. Your actual pill is now free to be whatever size you want
    Rectangle {
        id: pill
        
        // Explicit width/height so your animations work perfectly
        width: 150 // Bumped slightly so "12:00" text fits comfortably without clipping
        height: 34
        
        // This keeps your custom-sized pill dead center in the window space
        anchors.centerIn: parent
        
        color: "#0b1917"
        radius: Math.min(height / 2, 26)

        Behavior on width {
            NumberAnimation {
                duration: 100
                easing.type: Easing.Bezier
                easing.bezierCurve: [0.38, 1.21, 0.22, 1]
            }
        }

        Behavior on height {
            NumberAnimation {
                duration: 100
                easing.type: Easing.Bezier
                easing.bezierCurve: [0.38, 1.21, 0.22, 1]
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                panel.lock = !panel.lock // Toggle back to shell.qml
            }
        }

        Text {
            id: clocker
            color: "white"
            anchors.centerIn: parent
            font { weight: 600; pixelSize: 16 }

            Timer {
                id: clock
                interval: 1000
                running: true
                repeat: true
                triggeredOnStart: true
                onTriggered: {
                    var date = new Date()
                    var hours = date.getHours()
                    var minutes = date.getMinutes()
                    
                    hours = hours % 12
                    hours = hours ? hours : 12 
                    
                    var minutesStr = minutes < 10 ? '0' + minutes : minutes
                    var hoursStr = hours < 10 ? '0' + hours : hours
                    
                    clocker.text = hoursStr + ":" + minutesStr
                }
            }
        }
    }
}