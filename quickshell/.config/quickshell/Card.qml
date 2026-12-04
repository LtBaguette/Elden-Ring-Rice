// Card — one box on a tab page, framed like the game's menus: frame/plate.png (double
// engraved line, diamonds on the cut corners, gold brackets and scrolls) as a 9-slice
// image, a faint warm sheen at the top, and an optional Heading (`title`, `lore`).
// The plate is drawn at 2x for sharpness (laid out double size, scaled by half).
import QtQuick
import qs

Item {
    id: card
    default property alias content: inner.data
    property string title: ""
    property string lore: ""          // small italic name on the right of the heading
    property real headerReserve: 0    // free space at the heading's right (for buttons)
    property int padding: 12
    property bool sheen: true

    BorderImage {
        source: Theme.dir === "" ? "" : "file://" + Theme.frameDir + "/plate.png"
        width: card.width * 2
        height: card.height * 2
        scale: 0.5
        transformOrigin: Item.TopLeft
        border { left: 24; right: 24; top: 24; bottom: 24 }
        horizontalTileMode: BorderImage.Stretch
        verticalTileMode: BorderImage.Stretch
        smooth: true
    }

    // warm light from the top edge, like lamplight on metal
    Rectangle {
        visible: card.sheen
        x: 4; y: 4
        width: parent.width - 8
        height: Math.min(48, parent.height / 2)
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.08) }
            GradientStop { position: 1; color: "transparent" }
        }
    }

    Heading {
        id: heading
        visible: card.title !== ""
        x: card.padding - 2
        y: card.padding - 3
        width: card.width - 2 * card.padding + 2
        text: card.title
        lore: card.lore
        reserveRight: card.headerReserve
    }

    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: card.padding
        anchors.topMargin: card.title !== "" ? card.padding + heading.height + 6 : card.padding
    }
}
