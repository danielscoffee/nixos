import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.services

// Rounded Rosé Pine dropdown used by the bar (power button, tray menus).
//
// Rows: `prefix` (fixed rows, e.g. Back) followed by one row per `model`
// element. `model` is a JS array or a live object model (e.g. a tray menu);
// `mapItem` turns an element into row data:
//   { text, icon (glyph), iconSource (image), iconColor, trailing, enabled,
//     separator, submenu, ...anything the owner needs }
// Live models update rows in place, so clicks and hover survive app updates.
// rowAt(i) returns a row's data; ask({ title, action, color }) swaps in a
// Cancel/action confirm view.
// Keys: ↑/↓ Tab select, Enter/Space choose, → open submenu, ←/Backspace back,
// Esc close (or leave the confirm view). Closes on a click outside.
//
// Popup plumbing (anchoring, outside-click close, keyboard focus): BarPopup.
BarPopup {
    id: menu

    property var model: []
    property var mapItem: x => x
    property var prefix: []
    readonly property int count: prefix.length + mainRows.count

    property string header: ""
    property int minWidth: 220
    property int selected: -1
    property var confirmation: null
    property bool confirmYes: true
    property real confirmShownAt: 0
    // Room for the rows (card padding, header) in the space below the bar.
    readonly property int maxListHeight: availableHeight - 12 - (header !== "" ? 24 : 0)

    signal activated(int index)
    signal confirmed
    signal back

    function ask(conf) {
        confirmation = conf;
        confirmYes = true;
        confirmShownAt = Date.now();
    }

    function answer(yes) {
        if (!yes)
            confirmation = null;
        else if (Date.now() - confirmShownAt >= Session.confirmGuardMs)
            confirmed();
    }

    function rowItem(i) {
        return i < prefix.length ? prefixRows.itemAt(i) : mainRows.itemAt(i - prefix.length);
    }

    function rowAt(i) {
        return rowItem(i)?.entry ?? null;
    }

    function selectable(i) {
        const it = rowAt(i);
        return !!it && !it.separator && it.enabled !== false;
    }

    function step(dir) {
        const n = count;
        let i = selected < 0 ? (dir > 0 ? -1 : 0) : selected;
        for (let tries = 0; tries < n; tries++) {
            i = (i + dir + n) % n;
            if (selectable(i)) {
                selected = i;
                list.ensureVisible(i);
                return;
            }
        }
    }

    // Rows can update live (e.g. nm-applet rescans), so only scroll back to
    // the top on open or when the owner switches level (submenus).
    function resetScroll() {
        list.contentY = 0;
    }

    // No reset when `count` changes: live menus (nm-applet) briefly drop to
    // zero rows while refreshing, which would wipe the keyboard selection.
    // Every use of `selected` already checks the row exists.
    onOpened: {
        selected = -1;
        confirmation = null;
        resetScroll();
    }

    focusItem: keys
    body: card
    implicitWidth: card.implicitWidth
    implicitHeight: card.implicitHeight

    Rectangle {
        id: card

        anchors.fill: parent
        implicitWidth: Math.max(menu.minWidth, content.implicitWidth + 12)
        implicitHeight: content.implicitHeight + 12
        radius: Theme.windowRadius
        color: Theme.surface
        border.color: Theme.highlightMed
        border.width: 1

        Item {
            id: keys

            anchors.fill: parent
            focus: true

            Keys.onPressed: event => {
                const k = event.key;
                const enter = k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space;
                if (menu.confirmation) {
                    if (k === Qt.Key_Escape || k === Qt.Key_N)
                        menu.answer(false);
                    else if (k === Qt.Key_Left || k === Qt.Key_Right || k === Qt.Key_Tab || k === Qt.Key_Backtab)
                        menu.confirmYes = !menu.confirmYes;
                    else if (k === Qt.Key_Y)
                        menu.answer(true);
                    else if (enter)
                        menu.answer(menu.confirmYes);
                    else
                        return;
                } else {
                    if (k === Qt.Key_Escape)
                        menu.close();
                    else if (k === Qt.Key_Down || k === Qt.Key_Tab)
                        menu.step(1);
                    else if (k === Qt.Key_Up || k === Qt.Key_Backtab)
                        menu.step(-1);
                    else if (menu.selected >= 0 && (enter || (k === Qt.Key_Right && menu.rowAt(menu.selected)?.submenu)))
                        menu.activated(menu.selected);
                    else if (k === Qt.Key_Left || k === Qt.Key_Backspace)
                        menu.back();
                    else
                        return;
                }
                event.accepted = true;
            }
        }

        ColumnLayout {
            id: content

            anchors {
                fill: parent
                margins: 6
            }
            spacing: 1

            Text {
                visible: menu.header !== "" && !menu.confirmation
                Layout.leftMargin: 10
                Layout.topMargin: 3
                Layout.bottomMargin: 3
                text: menu.header
                color: Theme.subtle
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }

            // Rows scroll (wheel / keyboard) when they'd run past the screen,
            // instead of the popup sliding up over the bar.
            Flickable {
                id: list

                function ensureVisible(i) {
                    const row = menu.rowItem(i);
                    if (!row)
                        return;
                    if (row.y < contentY)
                        contentY = row.y;
                    else if (row.y + row.height > contentY + height)
                        contentY = row.y + row.height - height;
                }

                visible: !menu.confirmation
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(rows.implicitHeight, menu.maxListHeight)
                implicitWidth: rows.implicitWidth
                contentWidth: width
                contentHeight: rows.implicitHeight
                clip: true
                interactive: contentHeight > height
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: rows

                    width: list.width
                    spacing: 1

                    Repeater {
                        id: prefixRows

                        model: menu.prefix

                        delegate: MenuRow {
                            required property var modelData
                            required property int index

                            Layout.fillWidth: true
                            entry: modelData
                            highlighted: menu.selected === index
                            onHovered: menu.selected = index
                            onActivated: menu.activated(index)
                        }
                    }

                    Repeater {
                        id: mainRows

                        model: menu.model

                        delegate: MenuRow {
                            required property var modelData
                            required property int index
                            readonly property int rowIndex: menu.prefix.length + index

                            Layout.fillWidth: true
                            entry: menu.mapItem(modelData)
                            highlighted: menu.selected === rowIndex
                            onHovered: menu.selected = rowIndex
                            onActivated: menu.activated(rowIndex)
                        }
                    }
                }
            }

            // Confirm view: title + Cancel / action (action on the right, default).
            Text {
                visible: !!menu.confirmation
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 8
                Layout.bottomMargin: 8
                text: menu.confirmation?.title ?? ""
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: 14
            }

            RowLayout {
                visible: !!menu.confirmation
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: [false, true]

                    delegate: Rectangle {
                        id: btn

                        required property bool modelData
                        readonly property bool active: menu.confirmYes === modelData

                        Layout.fillWidth: true
                        implicitHeight: 32
                        implicitWidth: btnLabel.implicitWidth + 32
                        radius: 8
                        color: !active ? Theme.overlay : modelData ? (menu.confirmation?.color ?? Theme.love) : Theme.highlightMed

                        Text {
                            id: btnLabel

                            anchors.centerIn: parent
                            text: btn.modelData ? (menu.confirmation?.action ?? "") : "Cancel"
                            color: btn.active && btn.modelData ? Theme.base : Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: 13
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onPositionChanged: menu.confirmYes = btn.modelData
                            onClicked: menu.answer(btn.modelData)
                        }
                    }
                }
            }
        }
    }
}
