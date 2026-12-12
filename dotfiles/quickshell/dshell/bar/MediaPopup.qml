import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs
import qs.widgets

// Expanded media card: art, title/artist/album, seekable progress, controls.
// Click the art (or "Open") to raise the player window.
// Keys: Space play/pause, ←/→ previous/next, Esc close.
BarPopup {
    id: root

    required property MprisPlayer player
    property bool spotify: false

    function time(s) {
        const t = Math.max(0, Math.floor(s || 0));
        return `${Math.floor(t / 60)}:${String(t % 60).padStart(2, "0")}`;
    }

    focusItem: keys
    body: card
    implicitWidth: card.implicitWidth
    implicitHeight: card.implicitHeight

    // MPRIS doesn't push position updates; refresh every frame while the card
    // shows and plays, so the progress bar glides instead of ticking each
    // second. (Reading `position` is local extrapolation, no D-Bus call.)
    FrameAnimation {
        running: root.visible && (root.player?.isPlaying ?? false)
        onTriggered: root.player.positionChanged()
    }

    Rectangle {
        id: card

        anchors.fill: parent
        implicitWidth: 340
        implicitHeight: content.implicitHeight + 28
        radius: Theme.windowRadius
        color: Theme.surface
        border.color: Theme.highlightMed
        border.width: 1

        Item {
            id: keys

            anchors.fill: parent
            focus: true

            Keys.onPressed: event => {
                const p = root.player;
                if (event.key === Qt.Key_Escape)
                    root.close();
                else if (event.key === Qt.Key_Space && p?.canTogglePlaying)
                    p.togglePlaying();
                else if (event.key === Qt.Key_Right && p?.canGoNext)
                    p.next();
                else if (event.key === Qt.Key_Left && p?.canGoPrevious)
                    p.previous();
                else
                    return;
                event.accepted = true;
            }
        }

        ColumnLayout {
            id: content

            anchors {
                fill: parent
                margins: 14
            }
            spacing: 12

            RowLayout {
                spacing: 14

                // Album art; click raises the player.
                ClippingRectangle {
                    implicitWidth: 84
                    implicitHeight: 84
                    radius: 8
                    color: Theme.overlay

                    Image {
                        id: art

                        anchors.fill: parent
                        source: root.player?.trackArtUrl ?? ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        sourceSize.width: 168
                        sourceSize.height: 168
                        // Crossfades with the placeholder as art loads.
                        opacity: status === Image.Ready ? 1 : 0

                        Behavior on opacity {
                            EaseOut {
                                duration: Theme.popupMs
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        opacity: 1 - art.opacity
                        text: root.spotify ? "\uf1bc" : "\uf001"
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 30
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: root.player?.canRaise ?? false
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.player.raise();
                            root.close();
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    Text {
                        text: (root.spotify ? "\uf1bc " : "\uf001 ") + (root.player?.identity ?? "")
                        color: root.spotify ? Theme.foam : Theme.subtle
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.player?.trackTitle || "Nothing playing"
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        font.bold: true
                    }
                    Text {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: root.player?.trackArtist ?? ""
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Theme.subtle
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                    }
                    Text {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: root.player?.trackAlbum ?? ""
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }
                }
            }

            // Progress; click or drag to seek.
            ColumnLayout {
                visible: (root.player?.lengthSupported ?? false) && root.player.length > 0
                Layout.fillWidth: true
                spacing: 4

                Item {
                    id: bar

                    readonly property real progress: root.player && root.player.length > 0 ? Math.min(1, root.player.position / root.player.length) : 0

                    Layout.fillWidth: true
                    implicitHeight: 12

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 4
                        radius: 2
                        color: Theme.highlightMed
                    }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * bar.progress
                        height: 4
                        radius: 2
                        color: Theme.rose
                    }
                    Rectangle {
                        opacity: seek.containsMouse || seek.pressed ? 1 : 0
                        x: parent.width * bar.progress - width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 10
                        height: 10
                        radius: 5
                        color: Theme.text

                        Behavior on opacity {
                            EaseOut {}
                        }
                    }

                    MouseArea {
                        id: seek

                        function seekTo(x) {
                            root.player.position = root.player.length * Math.max(0, Math.min(1, x / width));
                        }

                        anchors.fill: parent
                        enabled: root.player?.canSeek ?? false
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPressed: mouse => seekTo(mouse.x)
                        onPositionChanged: mouse => {
                            if (pressed)
                                seekTo(mouse.x);
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: root.time(Math.min(root.player?.position ?? 0, root.player?.length ?? 0))
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }
                    Item {
                        Layout.fillWidth: true
                    }
                    Text {
                        text: root.time(root.player?.length)
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 14

                Item {
                    Layout.fillWidth: true
                }
                IconButton {
                    icon: "\uf048"
                    size: 30
                    enabled: root.player?.canGoPrevious ?? false
                    onClicked: root.player.previous()
                }
                IconButton {
                    icon: root.player?.isPlaying ? "\uf04c" : "\uf04b"
                    size: 40
                    filled: true
                    enabled: root.player?.canTogglePlaying ?? false
                    onClicked: root.player.togglePlaying()
                }
                IconButton {
                    icon: "\uf051"
                    size: 30
                    enabled: root.player?.canGoNext ?? false
                    onClicked: root.player.next()
                }
                Item {
                    Layout.fillWidth: true
                }
            }

            // Raise the player window.
            Text {
                visible: root.player?.canRaise ?? false
                Layout.alignment: Qt.AlignHCenter
                text: "\uf08e Open " + (root.player?.identity ?? "")
                color: openMouse.containsMouse ? Theme.text : Theme.subtle
                font.family: Theme.fontFamily
                font.pixelSize: 11

                Behavior on color {
                    HoverFade {}
                }

                MouseArea {
                    id: openMouse

                    anchors.fill: parent
                    anchors.margins: -4
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.player.raise();
                        root.close();
                    }
                }
            }
        }
    }
}
