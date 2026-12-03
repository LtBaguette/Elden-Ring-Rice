// Clock — big hours and minutes in Cinzel, with three small diamonds between, and the date.
import QtQuick
import Quickshell
import qs

Card {
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        anchors.centerIn: parent
        spacing: 6
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "HH")
            color: Theme.primary_hi
            font.family: Theme.serif
            font.pixelSize: 40
            font.weight: Font.Bold
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            Repeater {
                model: 3
                Rectangle {   // a small square turned 45° = diamond
                    width: 6; height: 6
                    rotation: 45
                    color: Theme.primary
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "mm")
            color: Theme.primary_hi
            font.family: Theme.serif
            font.pixelSize: 40
            font.weight: Font.Bold
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 6
            text: Qt.formatDateTime(clock.date, "ddd, d")
            color: Theme.fg_dim
            font.family: Theme.serif
            font.pixelSize: 14
            font.weight: Font.Bold
        }
    }
}
