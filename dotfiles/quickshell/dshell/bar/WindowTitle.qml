import QtQuick
import QtQuick.Layouts
import qs
import qs.services

// Title of the focused i3 window, plus " - stacked i/n" (or tabbed) when it
// sits in a stacked/tabbed container, since picom hides i3's title strip.
// Give it a width so long titles elide; the stack suffix never does.
RowLayout {
    spacing: 0

    BarText {
        Layout.fillWidth: true
        text: FocusedWindow.title
        textFormat: Text.PlainText
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
    }

    BarText {
        Layout.minimumWidth: implicitWidth
        visible: FocusedWindow.stackCount > 0
        text: ` - ${FocusedWindow.stackLayout} ${FocusedWindow.stackIndex}/${FocusedWindow.stackCount}`
        color: Theme.subtle
    }
}
