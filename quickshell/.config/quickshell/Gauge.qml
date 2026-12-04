// Gauge — a horizontal bar like the game's HP/FP/stamina bars: a dark recessed track with
// diamond end caps, a gold gradient fill with a bright leading edge, and notches every 10%.
// Optional `thumb`: a small diamond riding on the fill's end (for seek bars).
import QtQuick
import qs

Item {
    id: g
    property real value: 0            // 0..1
    property color tint: Theme.primary
    property bool thumb: false
    property bool notches: true
    implicitHeight: 10
    height: implicitHeight
    readonly property real v: Math.max(0, Math.min(1, value))

    // end caps
    Repeater {
        model: 2
        Rectangle {
            required property int index
            width: g.height * 0.8; height: width
            rotation: 45
            x: index === 0 ? -width / 2 : g.width - width / 2
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.bg
            border.color: Theme.primary_dark
            border.width: 1
        }
    }
    // track
    Rectangle {
        id: track
        anchors.fill: parent
        anchors.leftMargin: g.height * 0.6
        anchors.rightMargin: g.height * 0.6
        color: Qt.rgba(0, 0, 0, 0.55)
        border.color: Theme.primary_dark
        border.width: 1

        Rectangle {   // fill
            id: fill
            x: 1; y: 1
            height: parent.height - 2
            width: (parent.width - 2) * g.v
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Qt.darker(g.tint, 2.2) }
                GradientStop { position: 1; color: g.tint }
            }
            Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
            Rectangle {   // bright leading edge
                visible: g.v > 0.005
                anchors.right: parent.right
                width: 2; height: parent.height
                color: Theme.primary_hi
            }
            Rectangle {   // highlight along the top, like polished metal
                width: parent.width; height: 1
                color: Qt.rgba(1, 1, 1, 0.12)
            }
        }
        Repeater {   // notches every 10%
            model: g.notches ? 9 : 0
            Rectangle {
                required property int index
                x: (track.width) * (index + 1) / 10
                y: 1
                width: 1; height: track.height - 2
                color: Qt.rgba(0, 0, 0, 0.6)
            }
        }
    }
    Rectangle {
        visible: g.thumb
        width: g.height + 4; height: width
        rotation: 45
        x: track.x + 1 + (track.width - 2) * g.v - width / 2
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.primary_hi
        border.color: Theme.primary_dark
        border.width: 1
    }
}
