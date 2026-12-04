// Divider — horizontal separator with an ornate centre knot (frame/knot.png): the line
// fades in from both ends towards a diamond between two scrolls. Set `width`.
import QtQuick
import qs

Item {
    id: d
    property real knotWidth: 60       // 0 = plain fading line, no knot
    implicitHeight: 12
    height: implicitHeight

    Rectangle {
        anchors.left: parent.left
        anchors.right: knot.left
        anchors.verticalCenter: parent.verticalCenter
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 1; color: Theme.primary_dark }
        }
    }
    Image {
        id: knot
        anchors.centerIn: parent
        width: d.knotWidth; height: d.knotWidth / 5
        visible: d.knotWidth > 0
        source: Theme.dir === "" ? "" : "file://" + Theme.frameDir + "/knot.png"
        smooth: true; mipmap: true
    }
    Rectangle {
        anchors.left: knot.right
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.primary_dark }
            GradientStop { position: 1; color: "transparent" }
        }
    }
}
