// Heading — a section title the way the game writes them: a gold diamond-and-scroll
// flourish (frame/fleuron.png), the title in Cinzel, then a gold line that fades out.
// Optional `lore`: a small dim italic name on the right (e.g. "Strength" for the CPU).
import QtQuick
import qs

Item {
    id: h
    property string text: ""
    property string lore: ""
    property int size: 12
    property real reserveRight: 0     // keep this much free on the right (header buttons)
    implicitHeight: 16
    height: implicitHeight

    Image {
        id: fleuron
        anchors.verticalCenter: parent.verticalCenter
        width: 24; height: 10
        source: Theme.dir === "" ? "" : "file://" + Theme.frameDir + "/fleuron.png"
        smooth: true; mipmap: true
    }
    Text {
        id: label
        anchors.left: fleuron.right
        anchors.leftMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        text: h.text
        color: Theme.primary
        font.family: Theme.serif
        font.pixelSize: h.size
        font.weight: Font.Bold
        font.letterSpacing: 1.5
        style: Text.Raised; styleColor: "black"     // engraved look
    }
    Text {
        id: loreText
        // hidden when the card is too narrow for title + lore side by side
        visible: h.lore !== "" && fleuron.width + label.implicitWidth + implicitWidth + 28 + h.reserveRight <= h.width
        anchors.right: parent.right
        anchors.rightMargin: h.reserveRight
        anchors.verticalCenter: parent.verticalCenter
        text: h.lore
        color: Theme.fg_dim
        font.family: Theme.serif
        font.pixelSize: 10
        font.italic: true
        font.letterSpacing: 1
    }
    // the line, fading from dark gold to nothing
    Rectangle {
        anchors.left: label.right
        anchors.leftMargin: 8
        anchors.right: loreText.visible ? loreText.left : parent.right
        anchors.rightMargin: loreText.visible ? 8 : h.reserveRight
        anchors.verticalCenter: parent.verticalCenter
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.primary_dark }
            GradientStop { position: 1; color: "transparent" }
        }
    }
}
