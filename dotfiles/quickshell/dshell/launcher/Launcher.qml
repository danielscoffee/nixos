import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs

// Spotlight-style app launcher (replaces rofi's drun).
// Open: $mod+d, i.e. `quickshell ipc -c dshell call launcher toggle`.
// Type to filter. ↑/↓, Ctrl+P/N or Tab select, Enter launches, Esc clears
// the search then closes. Clicking another window closes it.
//
// Deliberately unanimated: it's opened from the keyboard many times a day,
// so it appears and reacts instantly, like Raycast (picom's fade is
// excluded for it too).
//
// A normal window that i3 floats and centres (for_window on the title), not
// a PanelWindow or popup, so i3 hands it keyboard focus. It stays loaded
// while hidden so opening it is just a map.
Scope {
    id: root

    property bool shown: false
    property string query: ""
    property int selected: 0
    // Launch counts by desktop entry id; frequently used apps rank higher.
    property var usage: ({})

    readonly property var apps: DesktopEntries.applications.values.filter(e => !e.noDisplay)
    readonly property var results: rank(query, apps, usage)

    // Hover only selects once the pointer has really moved since opening:
    // rows appearing under a resting pointer mustn't steal the selection.
    property var pointerOrigin: null
    property bool pointerArmed: false

    readonly property int rowHeight: 44
    readonly property int visibleRows: 8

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

    // Gap penalty if every character of `q` appears in `s` in order, else -1.
    function fuzzy(s, q) {
        let gaps = 0, at = -1;
        for (const c of q) {
            const i = s.indexOf(c, at + 1);
            if (i < 0)
                return -1;
            if (at >= 0)
                gaps += i - at - 1;
            at = i;
        }
        return gaps;
    }

    // Match tier for one app (higher is better), or -1.
    function match(e, q) {
        const name = e.name.toLowerCase();
        if (name === q)
            return 1000;
        if (name.startsWith(q))
            return 900;
        const words = name.split(/[\s\-_.:]+/).filter(w => w !== "");
        if (words.some(w => w.startsWith(q)))
            return 800;
        if (q.length > 1 && words.map(w => w[0]).join("").startsWith(q))
            return 750; // initials: "vsc" → Visual Studio Code
        if (name.includes(q))
            return 700;
        const bin = (e.command[0] ?? "").split("/").pop();
        const extra = [e.genericName, e.id, bin].concat(e.keywords).join(" ").toLowerCase();
        if (extra.includes(q))
            return 500;
        // Description and categories: "pass" → Bitwarden, "development".
        if ([e.comment].concat(e.categories).join(" ").toLowerCase().includes(q))
            return 400;
        const gaps = fuzzy(name, q.replace(/\s+/g, ""));
        if (gaps >= 0)
            return 300 - Math.min(gaps, 199);
        return -1;
    }

    function rank(q, apps, usage) {
        q = q.trim().toLowerCase();
        const hits = [];
        for (const e of apps) {
            const tier = q === "" ? 0 : match(e, q);
            if (tier < 0)
                continue;
            // Usage nudges within a tier: 1 launch +10, 7 +30, 100 +67.
            hits.push({ e: e, score: tier + 10 * Math.log2(1 + (usage[e.id] ?? 0)) });
        }
        hits.sort((a, b) => b.score - a.score || a.e.name.localeCompare(b.e.name));
        return hits.map(h => h.e);
    }

    function step(d) {
        if (results.length === 0)
            return;
        selected = Math.max(0, Math.min(results.length - 1, selected + d));
        list.positionViewAtIndex(selected, ListView.Contain);
    }

    function launch(e) {
        if (!e)
            return;
        const counts = Object.assign({}, usage);
        counts[e.id] = (counts[e.id] ?? 0) + 1;
        usage = counts;
        store.setText(JSON.stringify(counts));
        // DesktopEntry.execute() ignores Terminal=true.
        if (e.runInTerminal)
            Quickshell.execDetached(["kitty", "-e"].concat(e.command));
        else
            e.execute();
        shown = false;
    }

    function iconSource(icon) {
        return icon.startsWith("/") ? "file://" + icon : Quickshell.iconPath(icon, "application-x-executable");
    }

    onShownChanged: {
        if (!shown)
            return;
        field.text = "";
        selected = 0;
        pointerOrigin = null;
        pointerArmed = false;
        list.positionViewAtBeginning();
        field.forceActiveFocus();
    }
    onResultsChanged: {
        selected = 0;
        list.positionViewAtBeginning();
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            root.shown = !root.shown;
        }
        function open(): void {
            root.shown = true;
        }
        function close(): void {
            root.shown = false;
        }
    }

    FileView {
        id: store

        path: Quickshell.statePath("launcher-usage.json")
        printErrors: false // missing until the first launch
        onLoaded: {
            try {
                root.usage = JSON.parse(text()) ?? {};
            } catch (err) {
                root.usage = {};
            }
        }
    }

    FloatingWindow {
        visible: root.shown
        title: "dshell-launcher"
        implicitWidth: 640
        implicitHeight: 56 + 1 + 28 + root.visibleRows * (root.rowHeight + 2) + 8
        color: "transparent"

        Rectangle {
            id: card

            // Losing focus (a click on another window, a workspace switch)
            // closes it.
            readonly property bool active: Window.active

            onActiveChanged: if (!active)
                root.shown = false

            anchors.fill: parent
            radius: Theme.windowRadius // = picom corner-radius
            color: Theme.surface
            border.color: Theme.highlightMed
            border.width: 1

            ColumnLayout {
                anchors {
                    fill: parent
                    margins: 1
                }
                spacing: 0

                // Search field.
                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 56
                    Layout.leftMargin: 20
                    Layout.rightMargin: 20
                    spacing: 14

                    Text {
                        text: "\uf002"
                        color: Theme.subtle
                        font.family: Theme.fontFamily
                        font.pixelSize: 18
                    }

                    TextInput {
                        id: field

                        Layout.fillWidth: true
                        focus: true
                        clip: true
                        color: Theme.text
                        selectionColor: Theme.highlightHigh
                        selectedTextColor: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 20
                        onTextChanged: root.query = text

                        Keys.onPressed: event => {
                            const k = event.key;
                            const ctrl = event.modifiers & Qt.ControlModifier;
                            if (k === Qt.Key_Escape) {
                                if (field.text !== "")
                                    field.text = "";
                                else
                                    root.shown = false;
                            } else if (k === Qt.Key_Down || k === Qt.Key_Tab || (ctrl && k === Qt.Key_N)) {
                                root.step(1);
                            } else if (k === Qt.Key_Up || k === Qt.Key_Backtab || (ctrl && k === Qt.Key_P)) {
                                root.step(-1);
                            } else if (k === Qt.Key_PageDown) {
                                root.step(root.visibleRows);
                            } else if (k === Qt.Key_PageUp) {
                                root.step(-root.visibleRows);
                            } else if (k === Qt.Key_Return || k === Qt.Key_Enter) {
                                root.launch(root.results[root.selected]);
                            } else {
                                return;
                            }
                            event.accepted = true;
                        }

                        Text {
                            anchors.fill: parent
                            visible: field.text === ""
                            text: "Search apps"
                            color: Theme.muted
                            font: field.font
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: Theme.highlightMed
                }

                Text {
                    Layout.leftMargin: 18
                    Layout.topMargin: 10
                    Layout.bottomMargin: 4
                    text: "Applications"
                    color: Theme.subtle
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                ListView {
                    id: list

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.leftMargin: 6
                    Layout.rightMargin: 6
                    Layout.bottomMargin: 6
                    clip: true
                    spacing: 2
                    boundsBehavior: Flickable.StopAtBounds
                    model: root.results

                    delegate: Rectangle {
                        id: row

                        required property var modelData
                        required property int index
                        readonly property bool current: index === root.selected
                        // Generic name, or the description when that just
                        // repeats the name ("AnyDesk  AnyDesk").
                        readonly property string subtitle: modelData.genericName && modelData.genericName !== modelData.name ? modelData.genericName : modelData.comment

                        width: ListView.view.width
                        height: root.rowHeight
                        radius: 8
                        color: current ? Theme.overlay : "transparent"

                        RowLayout {
                            anchors {
                                fill: parent
                                leftMargin: 10
                                rightMargin: 14
                            }
                            spacing: 12

                            IconImage {
                                implicitSize: 28
                                asynchronous: true
                                source: root.iconSource(row.modelData.icon)
                            }
                            Text {
                                Layout.maximumWidth: row.width * 0.55
                                text: row.modelData.name
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: 14
                            }
                            Text {
                                Layout.fillWidth: true
                                text: row.subtitle
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: Theme.muted
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                            }
                            Text {
                                visible: row.current
                                text: "↵"
                                color: Theme.subtle
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                            }
                        }

                        MouseArea {
                            id: rowMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onPositionChanged: mouse => {
                                if (root.pointerMoved(rowMouse, mouse))
                                    root.selected = row.index;
                            }
                            onClicked: root.launch(row.modelData)
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: root.results.length === 0
                        text: "No results"
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                    }
                }
            }
        }
    }
}
