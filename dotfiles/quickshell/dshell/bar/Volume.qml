import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs

// Default sink volume. Scroll: +/-5%, left click: mute, right click: pavucontrol.
BarText {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real volume: sink?.audio?.volume ?? 0

    visible: sink !== null
    text: muted ? "\uf026 muted" : `\uf028 ${Math.round(volume * 100)}%`
    color: muted ? Theme.muted : Theme.fg

    // Binds the node so its audio properties are populated and writable.
    PwObjectTracker {
        objects: [root.sink]
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor

        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                Quickshell.execDetached(["pavucontrol"]);
            else if (root.sink?.audio)
                root.sink.audio.muted = !root.muted;
        }
        onWheel: wheel => {
            if (!root.sink?.audio)
                return;
            const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
            root.sink.audio.volume = Math.max(0, Math.min(1, root.volume + step));
        }
    }
}
