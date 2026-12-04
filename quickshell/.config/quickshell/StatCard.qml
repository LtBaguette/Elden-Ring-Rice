// StatCard — one Performance reading: heading (+ lore name), big number with a divider
// knot under it, a detail line, a history graph (last ~2 minutes, gold line over a faint
// grid) and a Gauge. Turns red above `warnAt`.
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
            style: Text.Raised; styleColor: "black"
        }
        Divider { width: parent.width; knotWidth: 45 }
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
            height: parent.height - 118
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
            // grid: dotted lines at 25 / 50 / 75 %, baseline below
            Repeater {
                model: 3
                Row {
                    required property int index
                    y: graph.height * (index + 1) / 4
                    spacing: 3
                    Repeater {
                        model: Math.max(0, Math.floor(graph.width / 5))
                        Rectangle { width: 2; height: 1; color: Theme.border }
                    }
                }
            }
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.primary_dark }
        }
        Item { width: 1; height: graph.visible ? 0 : parent.height - 118 }

        Gauge {
            width: parent.width
            value: card.value
            tint: card.tint
        }
    }
}
