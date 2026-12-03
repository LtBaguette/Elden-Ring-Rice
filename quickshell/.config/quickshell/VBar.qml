// VBar — a vertical level bar (0..1) that fills upward in gold.
// Click/drag to set, scroll to nudge by 5%. Emits `moved(value)`; the owner applies it.
import QtQuick
import qs

Item {
    id: bar
    property real value: 0          // 0..1
    property string icon: ""
    property bool dim: false        // e.g. muted
    signal moved(real v)
    signal rightClicked()

    Column {
        anchors.fill: parent
        spacing: 6

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Math.round(bar.value * 100)
            color: bar.dim ? Theme.fg_dim : Theme.fg
            font.family: Theme.serif
            font.pixelSize: 13
            font.weight: Font.Bold
        }

        // The track: dark slot with a thin border; the gold fill grows from the bottom
        Rectangle {
            id: track
            anchors.horizontalCenter: parent.horizontalCenter
            width: 14
            height: parent.height - 52
            color: Theme.bg
            border.color: Theme.primary_dark
            border.width: 1

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 2
                height: (parent.height - 4) * Math.max(0, Math.min(1, bar.value))
                gradient: Gradient {
                    GradientStop { position: 0; color: bar.dim ? Theme.fg_dim : Theme.primary_hi }
                    GradientStop { position: 1; color: bar.dim ? Theme.border : Theme.primary_dark }
                }
            }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -8          // a bit easier to hit than the thin bar
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                function set(y) { bar.moved(Math.max(0, Math.min(1, 1 - (y - 8) / track.height))); }
                onPressed: (e) => { if (e.button === Qt.RightButton) bar.rightClicked(); else set(e.y); }
                onPositionChanged: (e) => { if (pressed && pressedButtons & Qt.LeftButton) set(e.y); }
                onWheel: (e) => bar.moved(Math.max(0, Math.min(1, bar.value + (e.angleDelta.y > 0 ? 0.05 : -0.05))))
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: bar.icon
            color: bar.dim ? Theme.fg_dim : Theme.primary
            font.family: Theme.mono
            font.pixelSize: 18
        }
    }
}
