pragma Singleton

import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io

// Focused i3 window. Quickshell's I3 module only tracks workspaces, so this
// follows window events and re-reads the tree (`i3-msg -t get_tree`) when the
// event alone can't tell what has focus (startup, close, move, workspace switch)
// or where it sits in a stack (focus change, layout/split keybinding).
Singleton {
    id: root

    property string title: ""
    property string appClass: ""
    // Nearest stacked/tabbed container holding the focused window (i3 draws
    // its title strip, but picom hides it): "stacked" | "tabbed" | "", and the
    // 1-based position of the focused window's branch among its children.
    property string stackLayout: ""
    property int stackIndex: 0
    property int stackCount: 0

    function apply(node) {
        const isWindow = node?.window != null;
        title = isWindow ? (node.name ?? "") : "";
        appClass = isWindow ? (node.window_properties?.class ?? "") : "";
    }

    // Nodes from the root down to the focused one, or null.
    function focusedPath(node) {
        if (node.focused)
            return [node];
        for (const child of node.nodes.concat(node.floating_nodes)) {
            const path = focusedPath(child);
            if (path) {
                path.unshift(node);
                return path;
            }
        }
        return null;
    }

    function applyTree(treeRoot) {
        const path = focusedPath(treeRoot) ?? [];
        const focused = path[path.length - 1];
        apply(focused);

        let layout = "", index = 0, count = 0;
        if (focused?.window != null) {
            // Walk up to the workspace; floating windows sit in floating_nodes,
            // so indexOf misses them and they never count as stacked.
            for (let i = path.length - 2; i >= 0; i--) {
                const con = path[i];
                const pos = con.nodes.indexOf(path[i + 1]);
                if (pos >= 0 && (con.layout === "stacked" || con.layout === "tabbed")) {
                    layout = con.layout;
                    index = pos + 1;
                    count = con.nodes.length;
                    break;
                }
                if (con.type === "workspace")
                    break;
            }
        }
        stackLayout = layout;
        stackIndex = index;
        stackCount = count;
    }

    property bool refreshPending: false

    function refresh() {
        if (tree.running)
            refreshPending = true;
        else
            tree.running = true;
    }

    Component.onCompleted: refresh()

    Process {
        id: tree

        command: ["i3-msg", "-t", "get_tree"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.applyTree(JSON.parse(text));
                } catch (e) {
                    console.warn("FocusedWindow: bad get_tree output:", e);
                }
            }
        }
        onExited: {
            if (root.refreshPending) {
                root.refreshPending = false;
                running = true;
            }
        }
    }

    I3IpcListener {
        subscriptions: ["window", "workspace", "binding"]
        onIpcEvent: event => {
            if (event.type === "window") {
                const data = JSON.parse(event.data);
                if (data.change === "focus" || data.change === "title") {
                    if (data.container.focused)
                        root.apply(data.container);
                    // Title now, stack position once the tree is back.
                    if (data.change === "focus")
                        root.refresh();
                } else if (data.change !== "new" && data.change !== "urgent" && data.change !== "mark") {
                    root.refresh();
                }
            } else if (event.type === "workspace") {
                root.refresh();
            } else if (event.type === "binding") {
                // i3 has no event for layout changes; catch the keybindings.
                if (/\b(layout|split)\b/.test(JSON.parse(event.data).binding?.command ?? ""))
                    root.refresh();
            }
        }
    }
}
