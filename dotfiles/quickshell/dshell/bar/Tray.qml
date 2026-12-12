import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs
import qs.widgets

// Mini tray: StatusNotifierItem icons in a capsule; past `maxCollapsed` they
// fold behind a chevron. XEmbed-only apps don't show up (nm-applet needs
// `--indicator`).
// Left click: activate (menu-only items open their menu). Middle: secondary
// action. Right: the item's menu, drawn by dshell (TrayMenu). Scroll: passed on.
Rectangle {
    id: root

    readonly property var items: SystemTray.items.values
    readonly property int maxCollapsed: 3
    readonly property bool overflowing: items.length > maxCollapsed
    property bool expanded: false
    readonly property var shown: expanded || !overflowing ? items : items.slice(0, maxCollapsed)
    readonly property int slotSize: Theme.pillHeight - 2

    // Tooltip state. After the first tooltip, a neighbour's shows at once and
    // unanimated, until the pointer has been off the icons for 300 ms (Radix's
    // skipDelayDuration).
    property Item hoveredSlot: null
    property string hoveredName: ""
    property bool tipWarm: false
    property real tipHiddenAt: 0

    // Icons get recreated when the item list changes; drop any stale hover.
    onItemsChanged: hoveredSlot = null

    visible: items.length > 0
    implicitHeight: Theme.pillHeight
    implicitWidth: row.implicitWidth + 4
    radius: height / 2
    color: Theme.surface
    clip: true

    // Expanding reveals the folded icons. A width animation, as the widgets
    // beside the tray have to move with it.
    Behavior on implicitWidth {
        enabled: !Theme.reduceMotion

        EaseOut {
            duration: Theme.popupMs
        }
    }

    Row {
        id: row

        anchors {
            left: parent.left
            leftMargin: 2
            verticalCenter: parent.verticalCenter
        }
        spacing: 1

        Repeater {
            model: root.shown

            delegate: Rectangle {
                id: slot

                required property SystemTrayItem modelData

                Component.onDestruction: if (root.hoveredSlot === slot) root.hoveredSlot = null

                width: root.slotSize
                height: root.slotSize
                radius: width / 2
                color: mouse.containsMouse || menu.visible ? Theme.highlightMed : Theme.clear(Theme.highlightMed)
                scale: mouse.pressed && !Theme.reduceMotion ? Theme.pressScale : 1

                Behavior on color {
                    HoverFade {}
                }
                Behavior on scale {
                    EaseOut {}
                }

                Image {
                    anchors.centerIn: parent
                    width: 16
                    height: 16
                    source: slot.modelData.icon
                    sourceSize.width: 16
                    sourceSize.height: 16
                    smooth: true
                }

                MouseArea {
                    id: mouse

                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor

                    onContainsMouseChanged: {
                        if (containsMouse) {
                            // Timer before slot, so a cold tooltip never maps
                            // for a moment with the previous icon's name.
                            root.tipWarm = tipWindow.visible || Date.now() - root.tipHiddenAt < 300;
                            if (root.tipWarm)
                                tipTimer.stop();
                            else
                                tipTimer.restart();
                            root.hoveredName = slot.modelData.tooltipTitle || slot.modelData.title || slot.modelData.id;
                            root.hoveredSlot = slot;
                        } else if (root.hoveredSlot === slot) {
                            root.hoveredSlot = null;
                        }
                    }
                    onClicked: event => {
                        root.hoveredSlot = null;
                        const item = slot.modelData;
                        if (event.button === Qt.MiddleButton) {
                            item.secondaryActivate();
                        } else if (event.button === Qt.LeftButton && !item.onlyMenu) {
                            item.activate();
                        } else if (item.hasMenu) {
                            if (menu.visible)
                                menu.close();
                            else if (!menu.justClosed())
                                // Right-aligned: the tray sits at the right end of the bar.
                                menu.openBelow(slot, true, (Theme.barHeight - slot.height) / 2 + 6);
                        }
                    }
                    onWheel: wheel => slot.modelData.scroll(wheel.angleDelta.y, false)
                }

                TrayMenu {
                    id: menu

                    trayItem: slot.modelData
                }
            }
        }

        // Overflow chevron; turns to point back once expanded.
        Rectangle {
            visible: root.overflowing
            width: root.slotSize
            height: root.slotSize
            radius: width / 2
            color: chevronMouse.containsMouse ? Theme.highlightMed : Theme.clear(Theme.highlightMed)
            scale: chevronMouse.pressed && !Theme.reduceMotion ? Theme.pressScale : 1

            Behavior on color {
                HoverFade {}
            }
            Behavior on scale {
                EaseOut {}
            }

            Text {
                anchors.centerIn: parent
                text: "\uf054"
                rotation: root.expanded ? 180 : 0
                color: Theme.subtle
                font.family: Theme.fontFamily
                font.pixelSize: 10

                // In step with the tray's width.
                Behavior on rotation {
                    enabled: !Theme.reduceMotion

                    EaseOut {
                        duration: Theme.popupMs
                    }
                }
            }

            MouseArea {
                id: chevronMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.expanded = !root.expanded
            }
        }
    }

    Timer {
        id: tipTimer

        interval: 500
    }

    // Name of the hovered icon, under it.
    PopupWindow {
        id: tipWindow

        onVisibleChanged: {
            if (!visible) {
                root.tipHiddenAt = Date.now();
            } else if (root.tipWarm) {
                tipEnter.stop();
                tip.opacity = 1;
                tip.scale = 1;
            } else {
                tipEnter.restart();
            }
        }

        visible: root.hoveredSlot !== null && !tipTimer.running && root.hoveredName !== ""
        anchor.item: root.hoveredSlot ?? root
        anchor.rect.width: root.hoveredSlot?.width ?? 0
        anchor.rect.height: (root.hoveredSlot?.height ?? 0) + (Theme.barHeight - root.slotSize) / 2 + 6
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        color: "transparent"
        implicitWidth: tipLabel.implicitWidth + 16
        implicitHeight: 24

        // Grows down out of the icon: 125 ms strong ease-out, scale + fade.
        ParallelAnimation {
            id: tipEnter

            EaseOut {
                target: tip
                property: "opacity"
                from: 0
                to: 1
                duration: Theme.tooltipMs
            }
            EaseOut {
                target: tip
                property: "scale"
                from: Theme.reduceMotion ? 1 : Theme.tooltipScale
                to: 1
                duration: Theme.tooltipMs
            }
        }

        Rectangle {
            id: tip

            anchors.fill: parent
            transformOrigin: Item.Top
            radius: 8
            color: Theme.overlay
            border.color: Theme.highlightMed
            border.width: 1

            Text {
                id: tipLabel

                anchors.centerIn: parent
                text: root.hoveredName
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }
        }
    }
}
