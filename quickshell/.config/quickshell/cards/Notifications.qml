// Notifications card — the newest notifications (scrolls if there are many).
// Header: bell = Do Not Disturb on/off, broom = clear all. × on a notification dismisses it.
import QtQuick
import qs

Card {
    id: card
    title: "NOTIFICATIONS"

    Row {   // header buttons, top-right (next to the title)
        parent: card
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 8
        spacing: 12
        Text {
            text: Notifs.dnd ? "󰂛" : "󰂚"
            color: Notifs.dnd ? Theme.red_hi : Theme.primary
            font.family: Theme.mono
            font.pixelSize: 16
            MouseArea {
                anchors.fill: parent; anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                onClicked: Notifs.dnd = !Notifs.dnd
            }
        }
        Text {
            text: "󰃢"
            color: Notifs.history.length ? Theme.primary : Theme.fg_dim
            font.family: Theme.mono
            font.pixelSize: 16
            MouseArea {
                anchors.fill: parent; anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                onClicked: Notifs.clearAll()
            }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: Notifs.history.length === 0
        text: Notifs.dnd ? "Do Not Disturb" : "Nothing new"
        color: Theme.fg_dim
        font.family: Theme.mono
        font.pixelSize: 12
    }

    ListView {
        anchors.fill: parent
        clip: true
        spacing: 8
        model: Notifs.history
        delegate: Item {
            id: item
            required property var modelData
            width: ListView.view.width
            height: body.implicitHeight + 12

            NotifBody {
                id: body
                width: parent.width - 18
                entry: item.modelData
                bodyLines: 2
            }
            Text {   // dismiss
                anchors.top: parent.top
                anchors.right: parent.right
                text: "󰅖"
                color: Theme.fg_dim
                font.family: Theme.mono
                font.pixelSize: 12
                MouseArea {
                    anchors.fill: parent; anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: item.modelData.n.dismiss()
                }
            }
            Rectangle {   // thin divider
                anchors.bottom: parent.bottom
                width: parent.width; height: 1
                color: Theme.border
            }
        }
    }
}
