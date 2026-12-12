import QtQuick
import Quickshell
import qs

// A popup under a bar widget; base of dshell's dropdowns (menus, media card).
//
// X11 plumbing: PopupWindow.grabFocus grabs neither keyboard nor pointer under
// X11, so the popup takes keyboard focus itself (`focusItem`), and a
// transparent full-screen "catcher" popup under it turns any outside click
// into a close (that click isn't passed through, like macOS menus). Without a
// compositor the catcher shows as a dark screen until clicked.
//
// Motion: `body` grows out of the bar widget that opened it (scale + fade,
// 200 ms strong ease-out). Closing unmaps at once and picom fades it out, so
// the exit is shorter than the entrance and a close is never held up.
PopupWindow {
    id: popup

    // Gets keyboard focus while open.
    property Item focusItem: null
    // The drawn card, animated in on open.
    property Item body: null
    // Height left below the bar on this screen (set by openBelow).
    property int availableHeight: 600
    property real closedAt: 0
    property real openedAt: 0

    signal opened

    // Opens under `item` (a bar widget); `drop` is the extra space between the
    // item's bottom and the popup, e.g. to clear the bar pill.
    function openBelow(item, alignRight, drop) {
        anchor.item = item;
        anchor.rect.x = 0;
        anchor.rect.y = 0;
        anchor.rect.width = item.width;
        anchor.rect.height = item.height + drop;
        anchor.edges = Edges.Bottom | (alignRight ? Edges.Right : Edges.Left);
        anchor.gravity = Edges.Bottom | (alignRight ? Edges.Left : Edges.Right);
        anchor.adjustment = PopupAdjustment.Slide;
        // Grow from the corner under the trigger.
        if (body)
            body.transformOrigin = alignRight ? Item.TopRight : Item.TopLeft;

        const barWindow = item.QsWindow.window;
        availableHeight = barWindow.screen.height - barWindow.height - drop - Theme.gap;
        // Catcher first so the popup maps above it. It covers the bar's screen
        // from the bar window's origin (the bar sits at the screen's top-left).
        catcher.anchor.window = barWindow;
        catcher.implicitWidth = barWindow.screen.width;
        catcher.implicitHeight = barWindow.screen.height;
        catcher.visible = true;
        visible = true;
    }

    // Known X11 quirk: when the popup closes from a click on one of its own
    // items, X focus falls back to the root window and i3's refocus is
    // rejected. Typing still reaches the window under the pointer (normally
    // the app you were in) until i3's next focus change. Closing via Esc or
    // an outside click restores focus properly.
    function close() {
        visible = false;
    }

    // True right after the popup closed: the click that dismissed it (e.g. on
    // its own bar button) shouldn't immediately reopen it.
    function justClosed() {
        return Date.now() - closedAt < 250;
    }

    onVisibleChanged: {
        if (visible) {
            openedAt = Date.now();
            if (body)
                enter.restart();
            focusItem?.forceActiveFocus();
            // Keep the popup above its catcher whatever order they mapped in
            // (under it, every click would just close the popup), then take X
            // keyboard focus. Qt only sets input focus itself for WM-bypassing
            // windows; otherwise it asks the WM, which ignores unmanaged popups.
            // i3 refocuses the previous window on close.
            Qt.callLater(() => {
                const w = popup.focusItem?.Window.window;
                if (!w)
                    return;
                w.flags = w.flags | Qt.X11BypassWindowManagerHint;
                w.raise();
                w.requestActivate();
            });
            opened();
        } else {
            catcher.visible = false;
            closedAt = Date.now();
        }
    }

    color: "transparent"

    ParallelAnimation {
        id: enter

        EaseOut {
            target: popup.body
            property: "opacity"
            from: 0
            to: 1
            duration: Theme.popupMs
        }
        EaseOut {
            target: popup.body
            property: "scale"
            from: Theme.reduceMotion ? 1 : Theme.popupScale
            to: 1
            duration: Theme.popupMs
        }
    }

    PopupWindow {
        id: catcher

        anchor.rect.x: 0
        anchor.rect.y: 0
        anchor.edges: Edges.Top | Edges.Left
        anchor.gravity: Edges.Bottom | Edges.Right
        color: "transparent"

        MouseArea {
            // Named so picom can skip it (not painted, no fade/shadow):
            // compositing a full-screen translucent window on every open was
            // most of a dropdown's opening cost.
            readonly property var win: Window.window

            onWinChanged: if (win && win.title !== "dshell-catcher") win.title = "dshell-catcher"

            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            // A double-click / double-tap on the bar button lands its second
            // press here; don't let it close the popup it just opened.
            onPressed: if (Date.now() - popup.openedAt > 250) popup.close()
        }
    }
}
