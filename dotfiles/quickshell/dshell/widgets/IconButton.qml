import QtQuick
import qs

// Round glyph button (media controls). `filled` draws the accent disc.
Rectangle {
    id: button

    property string icon: ""
    property int size: 22
    property int iconSize: Math.round(size * 0.45)
    property bool filled: false
    property color fillColor: Theme.rose

    signal clicked

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    opacity: enabled ? 1 : 0.4
    color: filled ? (mouse.containsMouse ? Qt.lighter(fillColor, 1.08) : fillColor) : mouse.containsMouse ? Theme.highlightMed : Theme.clear(Theme.highlightMed)
    // Press feedback, on press rather than release.
    scale: mouse.pressed && !Theme.reduceMotion ? Theme.pressScale : 1

    Behavior on color {
        HoverFade {}
    }
    Behavior on scale {
        EaseOut {}
    }

    Text {
        anchors.centerIn: parent
        text: button.icon
        color: button.filled ? Theme.base : Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: button.iconSize
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
