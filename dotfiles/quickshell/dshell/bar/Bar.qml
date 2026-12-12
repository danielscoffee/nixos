import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.I3
import qs

// Full-width transparent dock strip with a floating rounded pill inside.
// (i3 forces dock windows to full width at the screen edge, so the inset and
// rounding are drawn here; picom skips docks for rounding/shadows.)
PanelWindow {
    id: bar

    required property ShellScreen modelData
    // i3 output for this screen; null if names don't match (widgets then show everything).
    readonly property var i3Monitor: I3.monitors.values.find(m => m.name === modelData.name) ?? null

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
    }
    // Reserves gap + bar; i3 adds its own gap below, matching the sides.
    implicitHeight: Theme.gap + Theme.barHeight
    color: "transparent"

    Rectangle {
        id: pill

        anchors {
            fill: parent
            topMargin: Theme.gap
            leftMargin: Theme.gap
            rightMargin: Theme.gap
        }
        radius: Theme.windowRadius
        color: Theme.bg
        border.color: Theme.highlightLow
        border.width: 1

        RowLayout {
            id: left

            anchors {
                left: parent.left
                leftMargin: (Theme.barHeight - Theme.pillHeight) / 2
                verticalCenter: parent.verticalCenter
            }
            spacing: Theme.spacing

            Workspaces {
                monitor: bar.i3Monitor
            }
            BindingMode {}
        }

        // Centered on the pill; elides before it reaches either side group.
        WindowTitle {
            anchors.centerIn: parent
            width: Math.max(0, Math.min(implicitWidth, pill.width - 2 * (Math.max(left.implicitWidth, right.implicitWidth) + 2 * Theme.spacing)))
            visible: !bar.i3Monitor || bar.i3Monitor.focused
        }

        RowLayout {
            id: right

            anchors {
                right: parent.right
                rightMargin: Theme.padding
                verticalCenter: parent.verticalCenter
            }
            spacing: Theme.spacing

            Media {}
            Tray {}
            Volume {}
            Battery {}
            Clock {}
            PowerButton {}
        }
    }
}
