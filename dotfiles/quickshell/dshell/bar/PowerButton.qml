import QtQuick
import qs
import qs.services
import qs.widgets

// Opens the power dropdown (the power key opens the full-screen menu instead).
BarText {
    id: button

    text: "\uf011"
    color: mouse.containsMouse || popup.visible || Session.powerMenuOpen ? Theme.love : Theme.subtle
    scale: mouse.pressed && !Theme.reduceMotion ? Theme.pressScale : 1

    Behavior on color {
        HoverFade {}
    }
    Behavior on scale {
        EaseOut {}
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        anchors.margins: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (popup.visible)
                popup.close();
            else if (!popup.justClosed())
                // Drop below the bar pill, plus a small gap.
                popup.openBelow(button, true, (Theme.barHeight - button.height) / 2 + 6);
        }
    }

    PowerPopup {
        id: popup
    }
}
