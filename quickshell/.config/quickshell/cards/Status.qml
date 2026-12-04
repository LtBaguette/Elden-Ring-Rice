// Status — your picture, the OS, Hyprland's version and how long the PC has been on.
// Picture: ~/.local/share/elden-rice/avatar.png (kept outside the repo).
import QtQuick
import Quickshell
import Quickshell.Io
import qs

Card {
    id: card
    title: "TARNISHED"
    lore: "Status"
    property string os: "Linux"
    property string wm: "Hyprland"
    property string uptime: ""

    Row {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 4
        spacing: 18

        // Picture in a sharp gold-bordered square with a diamond on each corner
        Rectangle {
            width: 56; height: 56
            color: "black"
            border.color: Theme.primary_dark
            border.width: 1
            Image {
                anchors.fill: parent
                anchors.margins: 1
                source: "file://" + Quickshell.env("HOME") + "/.local/share/elden-rice/avatar.png"
                fillMode: Image.PreserveAspectCrop
                smooth: true
                mipmap: true
            }
            Repeater {
                model: 4
                Rectangle {
                    required property int index
                    width: 7; height: 7
                    rotation: 45
                    x: (index % 2 ? parent.width : 0) - width / 2
                    y: (index > 1 ? parent.height : 0) - height / 2
                    color: Theme.primary_hi
                    border.color: Theme.primary_dark
                    border.width: 1
                }
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3
            Repeater {
                model: [["󰣇", card.os], ["", card.wm], ["󰔟", card.uptime]]
                Row {
                    required property var modelData
                    spacing: 10
                    Text {
                        width: 18
                        text: modelData[0]
                        color: Theme.primary
                        font.family: Theme.mono
                        font.pixelSize: 13
                    }
                    Text {
                        text: modelData[1]
                        color: Theme.fg
                        font.family: Theme.mono
                        font.pixelSize: 12
                    }
                }
            }
        }
    }

    FileView {
        path: "/etc/os-release"
        onLoaded: {
            const m = text().match(/^PRETTY_NAME="?([^"\n]*)"?/m);
            if (m) card.os = m[1];
        }
    }
    Process {
        command: ["hyprctl", "version", "-j"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try { card.wm = "Hyprland " + JSON.parse(text).tag.replace(/^v/, ""); } catch (e) {}
            }
        }
    }
    // /proc/uptime: seconds since boot (first number)
    FileView {
        id: up
        path: "/proc/uptime"
        onLoaded: {
            const s = Math.floor(parseFloat(text().split(" ")[0]));
            const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60);
            const parts = [];
            if (d) parts.push(d + (d === 1 ? " day" : " days"));
            if (h) parts.push(h + (h === 1 ? " hour" : " hours"));
            parts.push(m + (m === 1 ? " minute" : " minutes"));
            card.uptime = "up " + parts.join(", ");
        }
    }
    Timer {
        interval: 60000; running: true; repeat: true
        onTriggered: up.reload()
    }
}
