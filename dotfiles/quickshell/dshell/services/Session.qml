pragma Singleton

import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import qs

// Session actions + power menu state, shared by the full-screen power menu
// (power key / IPC), the bar's power dropdown, and IPC.
Singleton {
    id: root

    property bool powerMenuOpen: false

    readonly property var actions: [
        { id: "lock", label: "Lock Screen", icon: "\uf023", color: Theme.iris, confirm: false },
        { id: "suspend", label: "Suspend", icon: "\uf186", color: Theme.foam, confirm: true },
        { id: "logout", label: "Log Out", icon: "\uf08b", color: Theme.rose, confirm: true },
        { id: "reboot", label: "Restart", icon: "\uf021", color: Theme.gold, confirm: true },
        { id: "poweroff", label: "Shut Down", icon: "\uf011", color: Theme.love, confirm: true },
    ]

    function action(id) {
        return actions.find(a => a.id === id);
    }

    // Confirm clicks landing this soon after the confirm view appears are
    // ignored, so a double-click on an action can't also confirm it.
    readonly property int confirmGuardMs: 400

    property string uptime: ""

    function refreshUptime() {
        uptimeProc.running = true;
    }

    Process {
        id: uptimeProc

        command: ["cat", "/proc/uptime"]
        stdout: StdioCollector {
            onStreamFinished: {
                const s = Math.floor(parseFloat(text));
                const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60);
                root.uptime = "up " + (d ? `${d}d ` : "") + (d || h ? `${h}h ` : "") + `${m}m`;
            }
        }
    }

    function run(action) {
        powerMenuOpen = false;
        switch (action) {
        case "lock":
            // Give menus a moment to unmap so i3lock can grab the keyboard.
            Quickshell.execDetached(["sh", "-c", "sleep 0.2; exec i3lock -c 191724"]);
            break;
        case "suspend":
            Quickshell.execDetached(["systemctl", "suspend"]);
            break;
        case "logout":
            I3.dispatch("exit");
            break;
        case "reboot":
            Quickshell.execDetached(["systemctl", "reboot"]);
            break;
        case "poweroff":
            Quickshell.execDetached(["systemctl", "poweroff"]);
            break;
        default:
            console.warn("Session: unknown action", action);
        }
    }
}
