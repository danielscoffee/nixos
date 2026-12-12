import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.widgets

// A tray item's D-Bus menu drawn as a dshell popup. Submenus open in place,
// with a Back row on top.
PopupMenu {
    id: root

    required property SystemTrayItem trayItem
    property var stack: [] // open submenu entries, innermost last

    // Opener of the innermost open level. Every level keeps its own opener:
    // releasing a parent menu makes apps (e.g. nm-applet) drop its submenus.
    readonly property QsMenuOpener current: {
        const n = stack.length;
        if (n === 0)
            return rootOpener;
        return subOpeners.count === n ? subOpeners.objectAt(n - 1) : null;
    }

    // D-Bus menus mark keyboard mnemonics with "_" ("__" is a literal one).
    function clean(text) {
        return (text ?? "").replace(/__/g, "\u0001").replace(/_/g, "").replace(/\u0001/g, "_");
    }

    minWidth: 200
    prefix: stack.length ? [{ text: "Back", icon: "\uf053", back: true }, { separator: true }] : []
    // The live entry model, so rows update in place while the app changes them.
    model: current ? current.children : []
    mapItem: e => e.isSeparator ? { separator: true } : {
        text: clean(e.text),
        iconSource: e.icon,
        enabled: e.enabled,
        submenu: e.hasChildren,
        trailing: e.hasChildren ? "\uf054" : (e.buttonType !== QsMenuButtonType.None && e.checkState === Qt.Checked ? "\uf00c" : ""),
        entry: e
    }

    onOpened: stack = []
    onStackChanged: {
        selected = -1;
        resetScroll();
    }
    onBack: if (stack.length) stack = stack.slice(0, -1)
    onActivated: i => {
        const it = rowAt(i);
        if (!it)
            return;
        if (it.back)
            stack = stack.slice(0, -1);
        else if (it.submenu)
            stack = stack.concat([it.entry]);
        else {
            it.entry.triggered();
            close();
        }
    }

    // Menus are only loaded while shown.
    QsMenuOpener {
        id: rootOpener

        menu: root.visible ? root.trayItem.menu : null
    }

    Instantiator {
        id: subOpeners

        model: root.visible ? root.stack : []

        delegate: QsMenuOpener {
            required property var modelData

            menu: modelData
        }
    }
}
