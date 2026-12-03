// Calendar — this month, weeks starting on Monday. Today sits on a gold diamond.
// Days from the previous/next month are dimmed.
import QtQuick
import Quickshell
import qs

Card {
    id: card
    SystemClock {
        id: clock
        precision: SystemClock.Hours
    }

    // 42 cells (6 weeks x 7 days) starting at the Monday on/before the 1st of the month
    readonly property var cells: {
        const now = clock.date;
        const first = new Date(now.getFullYear(), now.getMonth(), 1);
        const offset = (first.getDay() + 6) % 7;            // Monday = 0
        const start = new Date(first.getFullYear(), first.getMonth(), 1 - offset);
        const out = [];
        for (let i = 0; i < 42; i++) {
            const d = new Date(start.getFullYear(), start.getMonth(), start.getDate() + i);
            out.push({
                day: d.getDate(),
                inMonth: d.getMonth() === now.getMonth(),
                today: d.toDateString() === now.toDateString()
            });
        }
        return out;
    }

    Column {
        anchors.fill: parent
        spacing: 4

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatDateTime(clock.date, "MMMM yyyy")
            color: Theme.primary
            font.family: Theme.serif
            font.pixelSize: 14
            font.weight: Font.Bold
            font.letterSpacing: 1
        }

        Grid {
            columns: 7
            width: parent.width
            readonly property real cellW: width / 7
            readonly property real cellH: (parent.height - 22) / 7

            Repeater {
                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                Text {
                    required property var modelData
                    width: parent.cellW; height: parent.cellH
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: modelData
                    color: Theme.fg
                    font.family: Theme.serif
                    font.pixelSize: 12
                    font.weight: Font.Bold
                }
            }
            Repeater {
                model: card.cells
                Item {
                    required property var modelData
                    width: parent.cellW; height: parent.cellH
                    Rectangle {
                        visible: modelData.today
                        anchors.centerIn: parent
                        width: Math.min(parent.width, parent.height) * 0.72
                        height: width
                        rotation: 45
                        color: Theme.primary
                    }
                    Text {
                        anchors.centerIn: parent
                        text: modelData.day
                        color: modelData.today ? Theme.bg : modelData.inMonth ? Theme.fg : Theme.fg_dim
                        opacity: modelData.inMonth || modelData.today ? 1 : 0.45
                        font.family: Theme.mono
                        font.pixelSize: 12
                        font.weight: modelData.today ? Font.Bold : Font.Normal
                    }
                }
            }
        }
    }
}
