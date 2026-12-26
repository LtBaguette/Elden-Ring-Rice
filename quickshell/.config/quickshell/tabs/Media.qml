// Media tab — whatever is playing (Spotify, Firefox, mpv...): any player that supports
// MPRIS, the standard Linux "media player remote control" interface.
// Shows the cover, title/artist/album, a live wave of the sound, a progress bar (click to jump) and controls.
// With several players open, buttons at the top-right switch between them.
import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs

Item {
    id: page
    readonly property var players: Mpris.players.values
    property int chosen: -1     // index picked by the user; -1 = automatic
    // automatic choice: the first one that's playing, else the first one
    readonly property var player: {
        if (chosen >= 0 && chosen < players.length) return players[chosen];
        return players.find(p => p.isPlaying) || players[0] || null;
    }

    function time(s) {
        s = Math.max(0, Math.floor(s));
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
    }

    // MPRIS doesn't push the position continuously; ask for it every second while playing
    Timer {
        interval: 1000
        running: page.visible && page.player !== null && page.player.isPlaying
        repeat: true
        onTriggered: page.player.positionChanged()
    }

    // ---- Rune circle ----------------------------------------------------------------
    // Large and slowly turning, always there: in the middle of the tab when nothing is
    // playing, behind the track info (right of the cover) when something is
    Sigil {
        anchors.verticalCenter: parent.verticalCenter
        x: (page.player ? info.x + info.width / 2 : page.width / 2) - width / 2
        width: page.height * 1.05; height: width
        strength: 0.13
    }

    // ---- Nothing playing ----------------------------------------------------------
    // A silent note and a line of flavour text
    Item {
        anchors.fill: parent
        visible: page.player === null
        Column {
            anchors.centerIn: parent
            spacing: 10
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "\u{f075b}"
                color: Theme.primary_dark
                font.family: Theme.mono
                font.pixelSize: 56
                style: Text.Raised; styleColor: "black"
            }
            Divider { width: 320; knotWidth: 70; anchors.horizontalCenter: parent.horizontalCenter }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Nothing is playing"
                color: Theme.fg
                font.family: Theme.serif
                font.pixelSize: 18
                font.weight: Font.Bold
                font.letterSpacing: 1
                style: Text.Raised; styleColor: "black"
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Only silence lingers in the Lands Between."
                color: Theme.fg_dim
                font.family: Theme.serif
                font.pixelSize: 12
                font.italic: true
            }
            Divider { width: 320; knotWidth: 70; anchors.horizontalCenter: parent.horizontalCenter }
        }
    }

    // ---- Player ---------------------------------------------------------------------
    Item {
        anchors.fill: parent
        visible: page.player !== null

        // Cover art on an ornate plate
        Card {
            id: cover
            width: parent.height; height: parent.height
            padding: 10
            sheen: false
            Image {
                id: art
                anchors.fill: parent
                source: page.player ? page.player.trackArtUrl : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
                mipmap: true
            }
            Rectangle {   // thin dark-gold line around the picture
                anchors.fill: parent
                color: "transparent"
                border.color: Theme.primary_dark
                border.width: 1
            }
            Sigil {   // no cover: a still sigil and a music note
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                width: parent.width * 0.9; height: width
                strength: 0.15
                turnSeconds: 0
            }
            Text {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                text: "\u{f075a}"
                color: Theme.primary_dark
                font.family: Theme.mono
                font.pixelSize: 96
            }
        }

        Item {
            id: info
            anchors.left: cover.right
            anchors.leftMargin: 28
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom

            // Player switcher (only with more than one player)
            Row {
                anchors.right: parent.right
                spacing: 6
                visible: page.players.length > 1
                Repeater {
                    model: page.players
                    Rectangle {
                        required property var modelData
                        required property int index
                        readonly property bool active: modelData === page.player
                        width: label.implicitWidth + 16; height: 22
                        color: active ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.2) : "transparent"
                        border.color: active ? Theme.primary : Theme.primary_dark
                        border.width: 1
                        Text {
                            id: label
                            anchors.centerIn: parent
                            text: modelData.identity
                            color: parent.active ? Theme.primary_hi : Theme.fg_dim
                            font.family: Theme.mono
                            font.pixelSize: 11
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.chosen = parent.index
                        }
                    }
                }
            }

            // The sound itself, rising out of the progress bar (stops when the panel closes)
            Wave {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: titles.bottom
                anchors.topMargin: 6
                anchors.bottom: controls.top
                active: page.visible && QsWindow.window !== null && QsWindow.window.visible
                        && page.player !== null && page.player.isPlaying
            }

            Column {
                id: titles
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 30
                spacing: 8

                Heading {
                    width: parent.width
                    text: page.player ? page.player.identity.toUpperCase() : ""
                }
                Text {
                    width: parent.width
                    text: page.player ? page.player.trackTitle || "Unknown title" : ""
                    color: Theme.primary_hi
                    font.family: Theme.serif
                    font.pixelSize: 26
                    font.weight: Font.Bold
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    style: Text.Raised; styleColor: "black"
                }
                Text {
                    width: parent.width
                    text: page.player ? page.player.trackArtist : ""
                    visible: text !== ""
                    color: Theme.fg
                    font.family: Theme.mono
                    font.pixelSize: 15
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    text: page.player ? page.player.trackAlbum : ""
                    visible: text !== ""
                    color: Theme.fg_dim
                    font.family: Theme.mono
                    font.pixelSize: 13
                    font.italic: true
                    elide: Text.ElideRight
                }
                Divider { width: parent.width; knotWidth: 70 }
            }

            // Progress bar + times, then the controls
            Column {
                id: controls
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                spacing: 14

                Item {
                    width: parent.width
                    height: 26
                    visible: page.player !== null && page.player.lengthSupported && page.player.length > 0
                    Gauge {
                        id: track
                        width: parent.width
                        thumb: true
                        notches: false
                        value: page.player && page.player.length > 0 ? page.player.position / page.player.length : 0
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -8
                            enabled: page.player !== null && page.player.canSeek
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: (e) => page.player.position = page.player.length * Math.max(0, Math.min(1, (e.x - 8) / track.width))
                        }
                    }
                    Text {
                        anchors.left: parent.left; anchors.bottom: parent.bottom
                        text: page.player ? page.time(page.player.position) : ""
                        color: Theme.fg_dim; font.family: Theme.mono; font.pixelSize: 11
                    }
                    Text {
                        anchors.right: parent.right; anchors.bottom: parent.bottom
                        text: page.player ? page.time(page.player.length) : ""
                        color: Theme.fg_dim; font.family: Theme.mono; font.pixelSize: 11
                    }
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 34

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "󰒮"
                        opacity: page.player && page.player.canGoPrevious ? 1 : 0.35
                        color: prevMouse.containsMouse ? Theme.primary_hi : Theme.primary
                        font.family: Theme.mono; font.pixelSize: 28
                        MouseArea {
                            id: prevMouse
                            anchors.fill: parent; anchors.margins: -6
                            hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: if (page.player && page.player.canGoPrevious) page.player.previous()
                        }
                    }

                    // Play/pause on a gold diamond
                    Item {
                        width: 62; height: 62
                        Rectangle {   // outer outline diamond
                            anchors.centerIn: parent
                            width: 56; height: 56
                            rotation: 45
                            color: "transparent"
                            border.color: Theme.primary_dark
                            border.width: 1
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            width: 44; height: 44
                            rotation: 45
                            color: playMouse.containsMouse ? Theme.primary_hi : Theme.primary
                            border.color: Theme.primary_dark
                            border.width: 2
                        }
                        Text {
                            anchors.centerIn: parent
                            text: page.player && page.player.isPlaying ? "󰏤" : "󰐊"
                            color: Theme.bg
                            font.family: Theme.mono; font.pixelSize: 26
                        }
                        MouseArea {
                            id: playMouse
                            anchors.fill: parent
                            hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: if (page.player && page.player.canTogglePlaying) page.player.togglePlaying()
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "󰒭"
                        opacity: page.player && page.player.canGoNext ? 1 : 0.35
                        color: nextMouse.containsMouse ? Theme.primary_hi : Theme.primary
                        font.family: Theme.mono; font.pixelSize: 28
                        MouseArea {
                            id: nextMouse
                            anchors.fill: parent; anchors.margins: -6
                            hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: if (page.player && page.player.canGoNext) page.player.next()
                        }
                    }
                }
            }
        }
    }
}
