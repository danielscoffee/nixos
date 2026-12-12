pragma Singleton

import QtQuick
import Quickshell

Singleton {
    // Space around the floating bar; matches i3 `gaps inner` so the bar lines
    // up with window edges.
    readonly property int gap: 10
    // Matches picom `corner-radius` and dunst `corner_radius`.
    readonly property int windowRadius: 12
    readonly property int barHeight: 30
    readonly property int pillHeight: barHeight - 8
    readonly property int padding: 12
    readonly property int spacing: 14
    readonly property int radius: pillHeight / 2 // capsules

    readonly property string fontFamily: "FiraCode Nerd Font"
    readonly property int fontSize: 12

    // Motion. Only pointer-driven changes animate: anything i3 keybindings
    // change (workspace focus, menu selection, binding mode) switches
    // instantly. Window open/close fades come from picom.
    // Curves are CSS cubic-bezier points as Easing.BezierSpline wants them.
    readonly property var easeOut: [0.23, 1, 0.32, 1, 1, 1] // entrances, press, expand
    readonly property var ease: [0.25, 0.1, 0.25, 1, 1, 1] // CSS `ease`: hover colour
    readonly property int fastMs: 160 // press feedback, hover
    readonly property int popupMs: 200 // dropdowns, tray expand
    readonly property int tooltipMs: 125
    readonly property real pressScale: 0.95 // bar controls are small; 0.97 doesn't read
    readonly property real popupScale: 0.95
    readonly property real tooltipScale: 0.97
    // X11 has no prefers-reduced-motion; set this instead. Keeps fades and
    // colour changes, drops scaling, rotation and the tray's width change.
    readonly property bool reduceMotion: false

    // `c` at zero alpha. Fade colours in from this, not from "transparent"
    // (transparent black, which darkens the first half of the fade).
    function clear(c) {
        return Qt.rgba(c.r, c.g, c.b, 0);
    }

    // Rosé Pine (main): https://rosepinetheme.com/palette
    readonly property color base: "#191724"
    readonly property color surface: "#1f1d2e"
    readonly property color overlay: "#26233a"
    readonly property color muted: "#6e6a86"
    readonly property color subtle: "#908caa"
    readonly property color text: "#e0def4"
    readonly property color love: "#eb6f92"
    readonly property color gold: "#f6c177"
    readonly property color rose: "#ebbcba"
    readonly property color pine: "#31748f"
    readonly property color foam: "#9ccfd8"
    readonly property color iris: "#c4a7e7"
    readonly property color highlightLow: "#21202e"
    readonly property color highlightMed: "#403d52"
    readonly property color highlightHigh: "#524f67"

    // Roles used by the widgets.
    readonly property color bg: base
    readonly property color fg: text
    readonly property color accent: rose
    readonly property color good: foam
    readonly property color warn: gold
    readonly property color bad: love
}
