// StatCard — one Performance reading: title, big number, a detail line, a history graph
// (last ~2 minutes, gold line) and a segmented bar. Turns red above `warnAt`.
import QtQuick
import qs

Card {
    id: card
    property string big: "–"          // e.g. "23%"
    property string detail: ""        // e.g. "5.2 / 15.4 GiB"
    property real value: 0            // 0..1 for the bar
    property var history: []          // 0..1 values, oldest first (empty = no graph)
    property real warnAt: 0.9
    readonly property color tint: value >= warnAt ? Theme.red_hi : Theme.primary

    Column {
        anchors.fill: parent
        spacing: 6

        Text {
            text: card.big
            color: card.value >= card.warnAt ? Theme.red_hi : Theme.primary_hi
            font.family: Theme.serif
            font.pixelSize: 30
            font.weight: Font.Bold
        }
        Text {
            width: parent.width
            text: card.detail
            color: Theme.fg_dim
            font.family: Theme.mono
            font.pixelSize: 11
            elide: Text.ElideRight
        }

        // History graph: a gold line with a faint fill under it
        Canvas {
            id: graph
            width: parent.width
            height: parent.height - 100
            visible: card.history.length > 1
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const h = card.history, n = 60;            // 60 samples x 2 s = 2 minutes
                const step = width / (n - 1);
                const x0 = width - (h.length - 1) * step;
                ctx.beginPath();
                for (let i = 0; i < h.length; i++) {
                    const x = x0 + i * step, y = height - h[i] * (height - 2) - 1;
                    if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
                }
                ctx.strokeStyle = card.tint;
                ctx.lineWidth = 1.5;
                ctx.stroke();
                ctx.lineTo(width, height);
                ctx.lineTo(x0, height);
                ctx.closePath();
                ctx.fillStyle = Qt.rgba(card.tint.r, card.tint.g, card.tint.b, 0.15);
                ctx.fill();
            }
            Connections {
                target: card
                function onHistoryChanged() { graph.requestPaint(); }
                function onTintChanged() { graph.requestPaint(); }
            }
            // baseline
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.border }
        }
        Item { width: 1; height: graph.visible ? 0 : parent.height - 100 }

        // Segmented bar: 20 sharp cells, lit up to the value
        Row {
            width: parent.width
            spacing: 2
            Repeater {
                model: 20
                Rectangle {
                    required property int index
                    width: (parent.width - 19 * 2) / 20
                    height: 8
                    color: (index + 0.5) / 20 <= card.value ? card.tint : Theme.bg
                    border.color: Theme.border
                    border.width: (index + 0.5) / 20 <= card.value ? 0 : 1
                }
            }
        }
    }
}
