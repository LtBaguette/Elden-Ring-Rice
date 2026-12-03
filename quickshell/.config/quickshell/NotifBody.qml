// NotifBody — how one notification looks (used by the toasts and the Dashboard card):
// app icon/image on the left; app name + time, summary (bold) and body on the right.
import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs

Row {
    id: row
    property var entry
    readonly property var n: entry ? entry.n : null
    property int bodyLines: 3
    spacing: 12

    // Picture: the notification's own image if it has one, else the app's icon
    Item {
        width: 36; height: 36
        visible: img.status === Image.Ready || icon.status === Image.Ready
        Image {
            id: img
            anchors.fill: parent
            source: row.n && row.n.image ? row.n.image : ""
            fillMode: Image.PreserveAspectCrop
            visible: status === Image.Ready
        }
        IconImage {
            id: icon
            anchors.fill: parent
            source: row.n && !row.n.image && row.n.appIcon ? Quickshell.iconPath(row.n.appIcon, true) : ""
            visible: !img.visible
        }
    }

    Column {
        width: row.width - (img.visible || icon.visible ? 48 : 0)
        spacing: 3
        Text {
            width: parent.width
            text: (row.n ? row.n.appName : "") + (row.entry ? "  ·  " + Qt.formatDateTime(row.entry.time, "HH:mm") : "")
            color: Theme.fg_dim
            font.family: Theme.serif
            font.pixelSize: 11
            font.weight: Font.Bold
            elide: Text.ElideRight
        }
        Text {
            width: parent.width
            text: row.n ? row.n.summary : ""
            color: row.n && row.n.urgency === NotificationUrgency.Critical ? Theme.red_hi : Theme.primary_hi
            font.family: Theme.mono
            font.pixelSize: 13
            font.weight: Font.Bold
            elide: Text.ElideRight
        }
        Text {
            width: parent.width
            visible: text !== ""
            text: row.n ? row.n.body : ""
            textFormat: Text.StyledText      // apps may send <b>, <i>, links
            color: Theme.fg
            font.family: Theme.mono
            font.pixelSize: 12
            wrapMode: Text.Wrap
            maximumLineCount: row.bodyLines
            elide: Text.ElideRight
        }
    }
}
