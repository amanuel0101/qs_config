import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.UPower
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io as Io

PanelWindow {
    id: panel

    anchors {
        top: true
    }

    implicitWidth: screen.width
    implicitHeight: 38

    color: "transparent"
    exclusionMode: ExclusionMode.Normal

    margins.top: (lock || mouse.containsMouse) ? 0 : -(height-5)

    property bool lock: false

    Binding {
        target: panel.WlrLayershell
        property: "exclusiveZone"
        value: panel.lock ? (panel.height) : 0
        when: panel.WlrLayershell != null
    }

    MouseArea {
        anchors.fill: parent
        id: mouse
        onClicked: panel.lock = !lock
        hoverEnabled: true
    }

        // Main UI Container Background Block
        Rectangle {
            id: main_container
            color: '#0b1917'
            radius: 20
            anchors.fill: parent

            // ==========================================
            // BACKEND ENGINE: App Drawer Trigger
            // ==========================================
            Io.Process {
                id: appDrawerLauncher
                command: ["omarchy-launch-walker"]
                running: false
            }

            // ==========================================
            // 1. LEFT SIDE ELEMENT: Arch Logo & Hyprland Workspaces
            // ==========================================
            Row {
                id: leftSideRow
                spacing: 12
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter

                // --- Arch Linux Logo Widget ---
                MouseArea {
                    id: archButton
                    width: archIcon.width
                    height: archIcon.height
                    anchors.verticalCenter: parent.verticalCenter


                    onClicked: {
                        appDrawerLauncher.running = true
                    }



                    Image {
                        id: archIcon
                        source: "arch.svg"
                        width: 22
                        height: 22
                        sourceSize.width: width
                        sourceSize.height: height
                        anchors.centerIn: parent

                        opacity: archButton.containsMouse ? 1.0 : 0.85
                    }
                }

                // --- Hyprland Workspaces ---
                Row {
                    id: workspaceRow
                    spacing: 10
                    anchors.verticalCenter: parent.verticalCenter

                    Repeater {
                        model: 6
                        Rectangle {
                            implicitHeight: text.implicitHeight + 5
                            implicitWidth: text.implicitWidth + 20
                            radius: 20
                            color: "black"
                            anchors.verticalCenter: parent.verticalCenter

                            property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1)
                            property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)

                            MouseArea {
                                anchors.fill: parent
                                onClicked: Hyprland.dispatch("workspace " + (index + 1))
                            }

                            Text {
                                id: text
                                text: index + 1
                                color: isActive ? '#f50b0b' : (ws ? '#FFF' : '#8c8a8a')
                                font { pixelSize: 14; bold: true }
                                anchors.centerIn: parent
                            }
                        }
                    }
                }
            }

            // ==========================================
            // 2. CENTER ELEMENT: System Clock & Date
            // ==========================================
            Text {
                id: timeDisplay
                color: "#FFF"
                font.pixelSize: 16
                font.bold: true
                font.family: "monospace"
                anchors.centerIn: parent

                Timer {
                    id: clock
                    interval: 1000
                    running: true
                    repeat: true
                    triggeredOnStart: true
                    onTriggered: {
                        var date = new Date()
                        var dateString = Qt.formatDate(date, "ddd, MMM d")
                        var timeString = Qt.formatTime(date, "hh:mm:ss AP")
                        timeDisplay.text = dateString + " | " + timeString
                    }
                }
            }

            // ==========================================
            // 3. RIGHT SIDE LAYOUT: Wi-Fi, Bluetooth, CPU & Battery
            // ==========================================
            Row {
                id: systemStatsRow
                spacing: 12   // Slightly widened spacing to balance 4 items neatly
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter

                // --- Wi-Fi Widget ---
                Row {
                    id: wifiRow
                    spacing: 5
                    anchors.verticalCenter: parent.verticalCenter
                    property bool isConnected: false

                        Io.Process {
                            id: wifiWatcher
                            command: ["bash", "-c", "nmcli -t -f DEVICE, STATE device | grep -E 'wlan|wifi' | grep -q 'connected' && echo 'true' || echo 'false'"]
                            running: true
                            stdout: Io.SplitParser {
                                onRead: (line) => { wifiRow.isConnected = (line.trim() === "true") }
                            }
                        }

                        Io.Process {
                            id: wifiManagerLauncher
                            command: ["omarchy-launch-wifi"]
                            running: false
                        }

                        Timer {
                            interval: 4000
                            running: true
                            repeat: true
                            triggeredOnStart: true
                            onTriggered: wifiWatcher.running = true
                        }

                        MouseArea {
                            width: wifiIcon.width
                            height: wifiIcon.height
                            anchors.verticalCenter: parent.verticalCenter
                            onClicked: { wifiManagerLauncher.running = true }

                            Image {
                                id: wifiIcon
                                source: !wifiRow.isConnected ? "wifi_on.svg" : "wifi_off.svg"
                                width: 20
                                height: 20
                                sourceSize.width: width
                                sourceSize.height: height
                                anchors.centerIn: parent
                            }
                        }
                    }

                    // --- Bluetooth Widget ---
                    Row {
                        id: bluetoothRow
                        spacing: 5
                        anchors.verticalCenter: parent.verticalCenter
                        property bool isPowered: false

                            // 1. BACKEND STATE ENGINE: Checks if Bluetooth is powered on
                            Io.Process {
                                id: bluetoothWatcher
                                command: ["bash", "-c", "bluetoothctl show | grep -q 'Powered: yes' && echo 'true' || echo 'false'"]
                                running: false
                                stdout: Io.SplitParser {
                                    onRead: (line) => { bluetoothRow.isPowered = (line.trim() === "true") }
                                }
                            }

                            // 2. LAUNCH ENGINE: Runs the omarchy bluetooth manager command
                            Io.Process {
                                id: bluetoothManagerLauncher
                                // Adjust this string if the exact launch command/script name differs
                                command: ["omarchy-launch-bluetooth"]
                                running: false
                            }

                            Timer {
                                interval: 4000
                                running: true
                                repeat: true
                                triggeredOnStart: true
                                onTriggered: bluetoothWatcher.running = true
                            }

                            // 3. INTERACTIVE HITBOX
                            MouseArea {
                                width: bluetoothIcon.width
                                height: bluetoothIcon.height
                                anchors.verticalCenter: parent.verticalCenter
                                onClicked: { bluetoothManagerLauncher.running = true }

                                Image {
                                    id: bluetoothIcon
                                    // Make sure you have "bluetooth_on.svg" and "bluetooth_off.svg" in your assets folder
                                    source: bluetoothRow.isPowered ? "bluetooth_on.svg" : "bluetooth_off.svg"
                                    width: 20
                                    height: 20
                                    sourceSize.width: width
                                    sourceSize.height: height
                                    anchors.centerIn: parent
                                }
                            }
                        }

                        // --- CPU Widget ---
                        Row {
                            id: cpuRow
                            spacing: 5
                            anchors.verticalCenter: parent.verticalCenter
                            property string cpuU: "0%"

                                property var prevUser: 0
                                    property var prevNice: 0
                                        property var prevSystem: 0
                                            property var prevIdle: 0
                                                property var prevIowait: 0
                                                    property var prevIrq: 0
                                                        property var prevSoftirq: 0

                                                            Io.Process {
                                                                id: cpuWatcher
                                                                command: ["cat", "/proc/stat"]
                                                                running: false
                                                                stdout: Io.SplitParser {
                                                                    onRead: (line) => {
                                                                    if (line.startsWith("cpu "))
                                                                    {
                                                                        var parts = line.split(/\s+/);
                                                                        var user = parseInt(parts[1]) || 0;
                                                                        var nice = parseInt(parts[2]) || 0;
                                                                        var system = parseInt(parts[3]) || 0;
                                                                        var idle = parseInt(parts[4]) || 0;
                                                                        var iowait = parseInt(parts[5]) || 0;
                                                                        var irq = parseInt(parts[6]) || 0;
                                                                        var softirq = parseInt(parts[7]) || 0;

                                                                        var deltaIdle = (idle - cpuRow.prevIdle) + (iowait - cpuRow.prevIowait);
                                                                        var deltaActive = (user - cpuRow.prevUser) + (nice - cpuRow.prevNice) + (system - cpuRow.prevSystem) + (irq - cpuRow.prevIrq) + (softirq - cpuRow.prevSoftirq);
                                                                        var totalDiff = deltaActive + deltaIdle;

                                                                        if (totalDiff > 0)
                                                                        {
                                                                            var loadPercentage = (deltaActive / totalDiff) * 100;
                                                                            cpuRow.cpuU = Math.ceil(loadPercentage) + "%";
                                                                        }

                                                                        cpuRow.prevUser = user; cpuRow.prevNice = nice; cpuRow.prevSystem = system;
                                                                        cpuRow.prevIdle = idle; cpuRow.prevIowait = iowait; cpuRow.prevIrq = irq; cpuRow.prevSoftirq = softirq;
                                                                    }
                                                                }
                                                            }
                                                        }

                                                        Io.Process {
                                                            id: btopLauncher
                                                            command: ["alacritty", "-e", "btop"]
                                                            running: false
                                                        }

                                                        Timer {
                                                            interval: 2000
                                                            running: true
                                                            repeat: true
                                                            triggeredOnStart: true
                                                            onTriggered: cpuWatcher.running = true
                                                        }

                                                        MouseArea {
                                                            id: cpuClickBox
                                                            width: cpuIcon.width + cpuLabel.width + cpuRow.spacing
                                                            height: 24
                                                            anchors.verticalCenter: parent.verticalCenter
                                                            onClicked: { btopLauncher.running = true }

                                                            Row {
                                                                spacing: 1
                                                                anchors.fill: parent

                                                                Image {
                                                                    id: cpuIcon
                                                                    source: "cpu.svg"
                                                                    width: 20
                                                                    height: 20
                                                                    sourceSize.width: width
                                                                    sourceSize.height: height
                                                                    anchors.verticalCenter: parent.verticalCenter
                                                                }

                                                                Text {
                                                                    id: cpuLabel
                                                                    text: cpuRow.cpuU
                                                                    color: "red"
                                                                    font.family: "monospace"
                                                                    font.bold: true
                                                                    font.pixelSize: 16
                                                                    anchors.verticalCenter: parent.verticalCenter
                                                                    horizontalAlignment: Text.AlignLeft
                                                                }
                                                            }
                                                        }
                                                    }

                                                    // --- Battery Widget ---
                                                    Row {
                                                        id: batteryRow
                                                        spacing: 5
                                                        anchors.verticalCenter: parent.verticalCenter

                                                        Image {
                                                            id: batteryIcon
                                                            source: panel.lock ? "pin.svg" : "battery.svg"
                                                            width: 20
                                                            height: 20
                                                            sourceSize.width: width
                                                            sourceSize.height: height
                                                            anchors.verticalCenter: parent.verticalCenter
                                                        }

                                                        Text {
                                                            id: batteryLabel
                                                            color: "#FFF"
                                                            font.pixelSize: 16
                                                            font.bold: true
                                                            font.family: "monospace"
                                                            text: (UPower.displayDevice.percentage*100).toFixed(0) + "%"
                                                            anchors.verticalCenter: parent.verticalCenter
                                                        }
                                                    }
                                                }
                                            }
                                        }