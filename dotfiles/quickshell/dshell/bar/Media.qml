import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs
import qs.widgets

// Spotify applet: title + previous / play-pause / next in the bar; click the
// title for the full card (MediaPopup). Scroll adjusts the player's volume
// when it supports that. Falls back to another MPRIS player (e.g. a browser)
// when Spotify isn't running.
Rectangle {
    id: root

    readonly property var players: Mpris.players.values
    readonly property MprisPlayer player: players.find(p => isSpotify(p)) ?? players.find(p => p.isPlaying) ?? players[0] ?? null
    readonly property bool spotify: player !== null && isSpotify(player)

    function isSpotify(p) {
        return (p.identity ?? "").toLowerCase() === "spotify" || p.desktopEntry === "spotify" || (p.dbusName ?? "").endsWith(".spotify");
    }

    visible: player !== null
    implicitHeight: Theme.pillHeight
    implicitWidth: row.implicitWidth + 10
    radius: height / 2
    color: Theme.surface

    // Popups and polling need a live player.
    onPlayerChanged: if (!player) card.close()

    RowLayout {
        id: row

        anchors {
            left: parent.left
            leftMargin: 8
            verticalCenter: parent.verticalCenter
        }
        spacing: 2

        // Icon + title: opens the card.
        Item {
            implicitWidth: titleRow.implicitWidth + 6
            implicitHeight: root.height

            RowLayout {
                id: titleRow

                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                Text {
                    text: root.spotify ? "\uf1bc" : "\uf001"
                    color: root.player?.isPlaying ? Theme.foam : Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                }
                Text {
                    Layout.maximumWidth: 180
                    text: root.player?.trackTitle || root.player?.identity || ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: titleMouse.containsMouse || card.visible ? Theme.text : Theme.subtle
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize

                    Behavior on color {
                        HoverFade {}
                    }
                }
            }

            MouseArea {
                id: titleMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (card.visible)
                        card.close();
                    else if (!card.justClosed())
                        // Centered-ish under the applet, below the bar pill.
                        card.openBelow(root, true, (Theme.barHeight - root.height) / 2 + 6);
                }
            }
        }

        IconButton {
            icon: "\uf048"
            enabled: root.player?.canGoPrevious ?? false
            onClicked: root.player.previous()
        }
        IconButton {
            icon: root.player?.isPlaying ? "\uf04c" : "\uf04b"
            enabled: root.player?.canTogglePlaying ?? false
            onClicked: root.player.togglePlaying()
        }
        IconButton {
            icon: "\uf051"
            enabled: root.player?.canGoNext ?? false
            onClicked: root.player.next()
        }
    }

    WheelHandler {
        enabled: root.player?.volumeSupported ?? false
        onWheel: event => {
            const v = root.player.volume + (event.angleDelta.y > 0 ? 0.05 : -0.05);
            root.player.volume = Math.max(0, Math.min(1, v));
        }
    }

    MediaPopup {
        id: card

        player: root.player
        spotify: root.spotify
    }
}
