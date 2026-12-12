import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.I3
import Quickshell.Io
import qs
import qs.services

// Full-screen power menu on the focused output.
// Open: power key, i.e. `quickshell ipc -c dshell call powermenu open`.
// (The bar's power button opens the smaller dropdown, bar/PowerPopup.qml.)
// Keys: ←/→ h/l Tab select, Enter/Space choose, y/n confirm, Esc back/close.
Scope {
    id: root

    readonly property var actions: Session.actions
    property real lastToggle: 0

    IpcHandler {
        target: "powermenu"

        // One power-key press can arrive twice (two power-button devices) or
        // auto-repeat; a second toggle right after the first is ignored.
        function toggle(): void {
            const now = Date.now();
            if (now - root.lastToggle < 500)
                return;
            root.lastToggle = now;
            Session.powerMenuOpen = !Session.powerMenuOpen;
        }
        function open(): void {
            Session.powerMenuOpen = true;
        }
        function close(): void {
            Session.powerMenuOpen = false;
        }
    }

    LazyLoader {
        active: Session.powerMenuOpen

        // A normal window asking for fullscreen, not a PanelWindow: i3 would
        // treat a full-screen panel as a dock (squashing the layout) and never
        // give it keyboard focus.
        FloatingWindow {
            id: win

            property int selected: 0
            property var pending: null // action awaiting confirmation
            property bool confirmYes: true
            property real pendingAt: 0
            property var pointerOrigin: null
            property bool pointerArmed: false

            // True once the pointer has really moved since the menu opened. Qt
            // sends hover moves when items appear under a resting pointer, which
            // must not steal the keyboard selection.
            function pointerMoved(area, mouse) {
                if (pointerArmed)
                    return true;
                const p = area.mapToItem(null, mouse.x, mouse.y);
                if (!pointerOrigin)
                    pointerOrigin = p;
                else
                    pointerArmed = Math.abs(p.x - pointerOrigin.x) + Math.abs(p.y - pointerOrigin.y) > 3;
                return pointerArmed;
            }

            function choose(action) {
                if (action.confirm) {
                    pending = action;
                    pendingAt = Date.now();
                    confirmYes = true;
                } else {
                    Session.run(action.id);
                }
            }

            function answer(yes) {
                if (!yes)
                    pending = null;
                else if (Date.now() - pendingAt >= Session.confirmGuardMs)
                    Session.run(pending.id);
            }

            Component.onCompleted: Session.refreshUptime()

            // i3 maps it on the focused workspace, i.e. the focused output.
            // Start at that output's full size so it never shows mid-resize.
            screen: Quickshell.screens.find(s => s.name === I3.focusedMonitor?.name) ?? Quickshell.screens[0]
            implicitWidth: screen?.width ?? 1920
            implicitHeight: screen?.height ?? 1080
            title: "dshell-powermenu"
            fullscreen: true
            // Mostly opaque, unblurred: blur under picom's xrender backend
            // made this menu lag badly (~300 ms per frame at 1440p).
            color: Qt.rgba(Theme.base.r, Theme.base.g, Theme.base.b, 0.85)

            // Click outside the card closes.
            MouseArea {
                id: backdrop
                anchors.fill: parent
                hoverEnabled: true
                onPositionChanged: mouse => win.pointerMoved(backdrop, mouse)
                onClicked: Session.powerMenuOpen = false
            }

            Item {
                anchors.fill: parent
                focus: true

                Keys.onPressed: event => {
                    const n = root.actions.length;
                    const k = event.key;
                    if (k === Qt.Key_Escape) {
                        if (win.pending)
                            win.pending = null;
                        else
                            Session.powerMenuOpen = false;
                    } else if (win.pending) {
                        if (k === Qt.Key_Left || k === Qt.Key_Right || k === Qt.Key_H || k === Qt.Key_L || k === Qt.Key_Tab || k === Qt.Key_Backtab)
                            win.confirmYes = !win.confirmYes;
                        else if (k === Qt.Key_Y)
                            win.answer(true);
                        else if (k === Qt.Key_N)
                            win.answer(false);
                        else if (k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space)
                            win.answer(win.confirmYes);
                        else
                            return;
                    } else {
                        if (k === Qt.Key_Left || k === Qt.Key_H || k === Qt.Key_Backtab)
                            win.selected = (win.selected + n - 1) % n;
                        else if (k === Qt.Key_Right || k === Qt.Key_L || k === Qt.Key_Tab)
                            win.selected = (win.selected + 1) % n;
                        else if (k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space)
                            win.choose(root.actions[win.selected]);
                        else
                            return;
                    }
                    event.accepted = true;
                }
            }

            Rectangle {
                id: card

                anchors.centerIn: parent
                width: content.implicitWidth + 48
                height: content.implicitHeight + 40
                radius: 12
                color: Theme.surface
                border.color: Theme.highlightMed
                border.width: 1

                // Swallow clicks so they don't reach the close-on-click backdrop.
                MouseArea {
                    anchors.fill: parent
                }

                ColumnLayout {
                    id: content

                    anchors.centerIn: parent
                    spacing: 18

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: win.pending ? `${win.pending.label}?` : Session.uptime
                        color: win.pending ? Theme.text : Theme.subtle
                        font.family: Theme.fontFamily
                        font.pixelSize: win.pending ? 18 : 13
                    }

                    // Action tiles.
                    Row {
                        visible: !win.pending
                        spacing: 10

                        Repeater {
                            model: root.actions

                            delegate: Rectangle {
                                id: tile

                                required property var modelData
                                required property int index
                                readonly property bool active: win.selected === index

                                width: 104
                                height: 100
                                radius: 10
                                color: active ? Theme.overlay : "transparent"
                                border.color: active ? modelData.color : "transparent"
                                border.width: 2

                                Column {
                                    anchors.centerIn: parent
                                    spacing: 10

                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: tile.modelData.icon
                                        color: tile.modelData.color
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 30
                                    }
                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: tile.modelData.label
                                        color: tile.active ? Theme.text : Theme.subtle
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 13
                                    }
                                }

                                MouseArea {
                                    id: tileMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onPositionChanged: mouse => {
                                        if (win.pointerMoved(tileMouse, mouse))
                                            win.selected = tile.index;
                                    }
                                    onClicked: win.choose(tile.modelData)
                                }
                            }
                        }
                    }

                    // Confirmation.
                    Row {
                        visible: win.pending !== null
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 12

                        Repeater {
                            model: [true, false]

                            delegate: Rectangle {
                                id: btn

                                required property bool modelData
                                readonly property bool active: win.confirmYes === modelData
                                readonly property color tint: modelData ? (win.pending?.color ?? Theme.love) : Theme.highlightHigh

                                width: 132
                                height: 38
                                radius: 8
                                color: active ? tint : Theme.overlay

                                Text {
                                    anchors.centerIn: parent
                                    text: btn.modelData ? (win.pending?.label ?? "") : "Cancel"
                                    color: btn.active && btn.modelData ? Theme.base : Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 13
                                }

                                MouseArea {
                                    id: btnMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onPositionChanged: mouse => {
                                        if (win.pointerMoved(btnMouse, mouse))
                                            win.confirmYes = btn.modelData;
                                    }
                                    onClicked: win.answer(btn.modelData)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
