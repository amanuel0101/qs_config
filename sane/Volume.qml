import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    spacing: 3

    property var sink: Pipewire.defaultAudioSink

    readonly property bool ready: sink && sink.ready
    readonly property bool muted: ready && sink.audio.muted
    readonly property int vol: ready ? Math.round(sink.audio.volume * 100) : 0

    readonly property string icon: {
        if (!ready) return String.fromCodePoint(0xF0581)
        if (muted) return String.fromCodePoint(0xF0E08)

        if (vol === 0) return String.fromCodePoint(0xF0581)
        if (vol < 30) return String.fromCodePoint(0xF057F)
        if (vol < 60) return String.fromCodePoint(0xF0580)

        return String.fromCodePoint(0xF057E)
    }

    Text {
        text: root.icon
        color: "#f5cd5b"

        font {
            family: "JetBrainsMono Nerd Font Propo"
            pixelSize: 19
        }
    }

    Text {
        text: {
            if (!root.ready) return "-"
            if (root.muted) return "muted"

            return root.vol + "%"
        }

        color: root.muted ? "#c4b09a" : "#f5e2c5"

        font {
            family: "SF Pro Display"
            weight: 600
            pixelSize: 13
        }
    }

    PwObjectTracker {
        objects: [root.sink]
    }
}