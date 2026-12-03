// Frame — the rice's claw-corner gold frame, at any size. Put content inside it.
// It's the theme's frame/card.png used as a "9-slice" image: the four 32x32 corners
// (with the claws) are drawn as-is, the edges and middle stretch to fit.
// The image is drawn at 2x for sharpness, so it's laid out at double size and scaled
// down by half.
import QtQuick

Item {
    id: frame
    default property alias content: inner.data   // children go inside the padding
    property int padding: 16

    BorderImage {
        source: Theme.dir === "" ? "" : "file://" + Theme.frameDir + "/card.png"
        width: frame.width * 2
        height: frame.height * 2
        scale: 0.5
        transformOrigin: Item.TopLeft
        border { left: 32; right: 32; top: 32; bottom: 32 }
        horizontalTileMode: BorderImage.Stretch
        verticalTileMode: BorderImage.Stretch
        smooth: true
    }

    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: frame.padding
    }
}
