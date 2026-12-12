import QtQuick
import qs.services
import qs.widgets

// Apple-menu style dropdown for the bar's power button. Items ending in "…"
// ask for confirmation inside the popup.
PopupMenu {
    id: root

    property string pendingId: ""

    // Lock / Suspend, then Restart / Shut Down, then Log Out (null = separator).
    readonly property var order: ["lock", "suspend", null, "reboot", "poweroff", null, "logout"]

    header: Session.uptime
    model: order.map(id => {
        if (id === null)
            return { separator: true };
        const a = Session.action(id);
        return { id: a.id, text: a.label + (a.confirm ? "…" : ""), icon: a.icon, iconColor: a.color, confirm: a.confirm };
    })

    onOpened: Session.refreshUptime()
    onActivated: i => {
        const it = rowAt(i);
        const a = Session.action(it.id);
        if (it.confirm) {
            pendingId = a.id;
            ask({ title: `${a.label} now?`, action: a.label, color: a.color });
        } else {
            close();
            Session.run(a.id);
        }
    }
    onConfirmed: {
        close();
        Session.run(pendingId);
    }
}
