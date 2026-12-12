import QtQuick
import QtQuick.Layouts
import qs

// One row of a dshell popup menu (power dropdown, tray menus), or a separator.
// `entry`: { text, icon (glyph), iconSource (image), iconColor, trailing,
//            enabled, separator, ... }
Rectangle {
    id: row

    property var entry: ({})
    property bool highlighted: false

    readonly property bool separator: !!entry?.separator
    readonly property string icon: entry?.icon ?? ""
    readonly property string iconSource: entry?.iconSource ?? ""
    readonly property color iconColor: entry?.iconColor ?? Theme.subtle
    readonly property string text: entry?.text ?? ""
    readonly property string trailing: entry?.trailing ?? ""

    signal activated
    signal hovered

    enabled: entry?.enabled !== false
    implicitWidth: separator ? 0 : layout.implicitWidth + 20
    implicitHeight: separator ? 9 : 30
    radius: 8
    color: highlighted && enabled && !separator ? Theme.overlay : "transparent"

    Rectangle {
        visible: row.separator
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: 8
            rightMargin: 8
        }
        height: 1
        color: Theme.highlightMed
    }

    RowLayout {
        id: layout

        visible: !row.separator
        anchors {
            fill: parent
            leftMargin: 10
            rightMargin: 10
        }
        spacing: 10

        // Fixed icon slot so labels line up whether or not a row has an icon.
        Item {
            implicitWidth: 16
            implicitHeight: 16

            Text {
                anchors.centerIn: parent
                visible: row.icon !== ""
                text: row.icon
                color: row.enabled ? row.iconColor : Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 14
            }
            Image {
                anchors.fill: parent
                visible: row.icon === "" && row.iconSource !== ""
                source: row.iconSource
                sourceSize.width: 16
                sourceSize.height: 16
                smooth: true
            }
        }

        Text {
            Layout.fillWidth: true
            text: row.text
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: row.enabled ? Theme.text : Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: 13
        }

        Text {
            visible: row.trailing !== ""
            text: row.trailing
            color: Theme.subtle
            font.family: Theme.fontFamily
            font.pixelSize: 11
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: !row.separator
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: row.hovered()
        onClicked: row.activated()
    }
}
