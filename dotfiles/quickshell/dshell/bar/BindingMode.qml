import QtQuick
import Quickshell.I3
import qs

// Shows the active i3 binding mode (e.g. "resize"); hidden in "default".
Rectangle {
    id: root

    property string mode: "default"

    visible: mode !== "default"
    implicitWidth: label.implicitWidth + 12
    implicitHeight: Theme.pillHeight
    radius: Theme.radius
    color: Theme.warn

    BarText {
        id: label
        anchors.centerIn: parent
        text: root.mode
        color: Theme.bg
    }

    I3IpcListener {
        subscriptions: ["mode"]
        // The listener also receives the subscribe reply; only take mode events.
        onIpcEvent: event => {
            if (event.type === "mode")
                root.mode = JSON.parse(event.data).change;
        }
    }
}
