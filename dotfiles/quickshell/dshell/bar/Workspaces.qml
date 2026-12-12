import QtQuick
import Quickshell.I3
import qs
import qs.widgets

// Workspaces on this bar's i3 output; all of them if `monitor` is null.
Row {
    id: root

    required property var monitor

    spacing: 4

    Repeater {
        model: I3.workspaces.values
            .filter(ws => !root.monitor || ws.monitor === root.monitor)
            .sort((a, b) => a.number - b.number)

        delegate: Rectangle {
            id: pill

            required property var modelData

            implicitWidth: Math.max(Theme.pillHeight, label.implicitWidth + 12)
            implicitHeight: Theme.pillHeight
            radius: Theme.radius
            // Focus/urgency change from i3 keybindings, so they switch
            // instantly; only the pointer's hover and press animate.
            color: modelData.urgent ? Theme.bad
                : modelData.focused ? Theme.accent
                : modelData.active ? Theme.overlay
                : "transparent"
            scale: mouse.pressed && !Theme.reduceMotion ? Theme.pressScale : 1

            Behavior on scale {
                EaseOut {}
            }

            // Hover tint, drawn under the pill's own colour (z < 0) so it only
            // shows on workspaces that have none.
            Rectangle {
                z: -1
                anchors.fill: parent
                radius: parent.radius
                color: mouse.containsMouse ? Theme.overlay : Theme.clear(Theme.overlay)

                Behavior on color {
                    HoverFade {}
                }
            }

            BarText {
                id: label
                anchors.centerIn: parent
                text: pill.modelData.name
                color: pill.modelData.focused || pill.modelData.urgent ? Theme.bg
                    : pill.modelData.active ? Theme.fg
                    : Theme.muted
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: pill.modelData.activate()
            }
        }
    }

    WheelHandler {
        onWheel: event => I3.dispatch(event.angleDelta.y > 0 ? "workspace prev_on_output" : "workspace next_on_output")
    }
}
