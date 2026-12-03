// Card — one box on a tab page: dark, sharp corners, thin dark-gold border.
// (The claw frame is only on the outer panel, so the inside doesn't get busy.)
// Optional `title` is shown small, in Cinzel, at the top-left.
import QtQuick
import qs

Rectangle {
    id: card
    default property alias content: inner.data
    property string title: ""
    property int padding: 12

    color: Qt.rgba(Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.7)
    border.color: Theme.primary_dark
    border.width: 1
    radius: 0

    Text {
        id: heading
        visible: card.title !== ""
        text: card.title
        x: card.padding; y: card.padding - 2
        color: Theme.primary
        font.family: Theme.serif
        font.pixelSize: 12
        font.weight: Font.Bold
        font.letterSpacing: 1
    }

    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: card.padding
        anchors.topMargin: card.title !== "" ? card.padding + heading.height + 4 : card.padding
    }
}
