// Dashboard tab — layout (sizes in px, panel content area is about 836 x 366):
//   [ Weather ][ Status            ][ Notifications ]
//   [Clock][ Calendar     ][Sliders][      ...      ]
import QtQuick
import qs
import qs.cards

Item {
    id: page
    readonly property int gap: 10
    readonly property int rightW: 240
    readonly property int row1H: 112

    Weather {
        id: weather
        x: 0; y: 0
        width: 220; height: page.row1H
    }
    Status {
        x: weather.width + page.gap; y: 0
        width: page.width - page.rightW - page.gap * 2 - weather.width
        height: page.row1H
    }

    Clock {
        id: clock
        x: 0; y: page.row1H + page.gap
        width: 110; height: page.height - y
    }
    Sliders {
        id: sliders
        width: 130; height: page.height - y
        x: page.width - page.rightW - page.gap - width
        y: page.row1H + page.gap
    }
    Calendar {
        x: clock.width + page.gap; y: page.row1H + page.gap
        width: sliders.x - x - page.gap
        height: page.height - y
    }

    // Notifications (step 3)
    Card {
        x: page.width - page.rightW; y: 0
        width: page.rightW; height: page.height
        title: "NOTIFICATIONS"
        Text {
            anchors.centerIn: parent
            text: "Nothing new"
            color: Theme.fg_dim
            font.family: Theme.mono
            font.pixelSize: 12
        }
    }
}
