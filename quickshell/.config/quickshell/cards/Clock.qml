// Clock — big hours and minutes in Cinzel with an ornate knot between, and the date.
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
            style: Text.Raised; styleColor: "black"
        }
        Divider {   // ornate knot between hours and minutes
            anchors.horizontalCenter: parent.horizontalCenter
            width: 84
            knotWidth: 55
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "mm")
            color: Theme.primary_hi
            font.family: Theme.serif
            font.pixelSize: 40
            font.weight: Font.Bold
            style: Text.Raised; styleColor: "black"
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
