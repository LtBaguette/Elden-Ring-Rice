// WallpaperPicker - a strip of slanted wallpaper cards over the desktop (SUPER+W).
//
// Adapted from pocket-dots by Diego Malagrida (https://github.com/diegoMalagrida/pocket-dots),
// GPL-3.0 (see LICENSES/GPL-3.0.txt). Changed for this rice: theme colours, sizes, opens on
// the current wallpaper, IPC, touchpad scrolling.
//
//   qs ipc call wallpaper toggle     open / close
//   arrows or scroll = browse, Enter or click the big card = use it, Esc or click outside = close
//   double-tap left / right = jump to the first / last wallpaper
//
// The cards show small copies (~/.cache/elden-rice/wallpaper-thumbs, made by
// `elden-wallfx thumbs` each time this opens), because decoding 8K pictures is slow.
// A copy is called "<original name>.jpg", so dropping that ending gives the original.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Qt.labs.folderlistmodel

PanelWindow {
    id: win
    property bool open: false

    readonly property string home: Quickshell.env("HOME")
    readonly property string wallsDir: home + "/Pictures/Wallpapers/Elden Ring"
    readonly property string thumbsDir: home + "/.cache/elden-rice/wallpaper-thumbs"

    // ---- Sizes (logical pixels) ----
    readonly property real cardW: 360
    readonly property real cardH: 225
    readonly property real skew: -0.35       // slant of the cards
    readonly property real step: 180         // distance between cards
    readonly property real sideScale: 0.56   // size of the neighbours

    visible: open || stage.opacity > 0       // stay until the fade-out ends
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "elden-wallpaper"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function apply(i) {
        if (i < 0 || i >= walls.count) return;
        const name = walls.get(i, "fileName").replace(/\.jpg$/, "");
        Quickshell.execDetached([home + "/.local/bin/elden-wallpaper", wallsDir + "/" + name]);
        open = false;
    }

    onOpenChanged: {
        if (!open) return;
        stage.forceActiveFocus();
        thumbs.running = true;
        // start on the wallpaper in use (elden-wallpaper writes its path to this file)
        current.reload();
        const name = current.text().trim().split("/").pop() + ".jpg";
        for (let i = 0; i < walls.count; i++) {
            if (walls.get(i, "fileName") === name) {
                strip.currentIndex = i;
                strip.positionViewAtIndex(i, ListView.Center);
                break;
            }
        }
    }

    FileView {
        id: current
        path: win.home + "/.local/state/elden-rice/wallpaper"
        blockLoading: true
        printErrors: false
    }

    // Opening is when a newly added picture gets its card, and then its outline
    // map (slow the first time, so it's made while you browse).
    Process {
        id: thumbs
        running: true
        command: [win.home + "/.local/bin/elden-wallfx", "thumbs"]
        onExited: {
            // first run ever: the folder didn't exist yet, so point the list at it again
            if (walls.count === 0) { walls.folder = ""; walls.folder = "file://" + win.thumbsDir; }
            if (win.open) warm.running = true;
        }
    }
    Process {
        id: warm
        command: ["nice", "-n", "15", win.home + "/.local/bin/elden-wallfx", "warm"]
    }

    FolderListModel {
        id: walls
        folder: "file://" + win.thumbsDir
        nameFilters: ["*.jpg"]
        showDirs: false
        sortField: FolderListModel.Name
    }

    IpcHandler {
        target: "wallpaper"
        function toggle(): void { win.open = !win.open; }
        function open(): void { win.open = true; }
        function close(): void { win.open = false; }
    }

    HyprlandFocusGrab {
        windows: [win]
        active: win.open
        onCleared: win.open = false
    }

    Item {
        id: stage
        anchors.fill: parent
        focus: true
        opacity: win.open ? 1 : 0
        Behavior on opacity {
            NumberAnimation { duration: win.open ? 210 : 110; easing.type: win.open ? Easing.OutCubic : Easing.InCubic }
        }

        Keys.onEscapePressed: win.open = false
        // One tap moves one card; a second tap of the same arrow within doubleTapMs jumps to
        // that end. Holding the key (auto-repeat) only browses.
        readonly property int doubleTapMs: 250
        property int lastArrow: 0
        property real lastArrowTime: 0
        function arrow(e) {
            const left = e.key === Qt.Key_Left;
            if (!e.isAutoRepeat) {
                const now = Date.now();
                const doubled = e.key === lastArrow && now - lastArrowTime < doubleTapMs;
                lastArrow = e.key;
                lastArrowTime = now;
                if (doubled) {
                    strip.currentIndex = left ? 0 : walls.count - 1;
                    return;
                }
            }
            if (left) strip.decrementCurrentIndex();
            else strip.incrementCurrentIndex();
        }
        Keys.onLeftPressed: e => arrow(e)
        Keys.onRightPressed: e => arrow(e)
        Keys.onReturnPressed: win.apply(strip.currentIndex)
        Keys.onEnterPressed: win.apply(strip.currentIndex)

        // One card per wheel notch (120 units). Touchpads send many small steps: add them up.
        WheelHandler {
            property real sum: 0
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: e => {
                sum += Math.abs(e.angleDelta.x) > Math.abs(e.angleDelta.y) ? e.angleDelta.x : e.angleDelta.y;
                while (sum >= 120) { strip.decrementCurrentIndex(); sum -= 120; }
                while (sum <= -120) { strip.incrementCurrentIndex(); sum += 120; }
            }
        }

        MouseArea { anchors.fill: parent; onClicked: win.open = false }   // click outside

        ListView {
            id: strip
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: win.cardH + 40
            orientation: ListView.Horizontal
            model: walls
            cacheBuffer: 2500
            // keep the selected card in the middle
            highlightRangeMode: ListView.StrictlyEnforceRange
            preferredHighlightBegin: (width - win.step) / 2
            preferredHighlightEnd: (width + win.step) / 2
            highlightMoveDuration: 420
            snapMode: ListView.SnapToItem
            boundsBehavior: Flickable.StopAtBounds
            keyNavigationWraps: true      // right on the last card goes to the first, and back

            delegate: Item {
                id: slot
                required property int index
                required property url fileUrl
                width: win.step
                height: strip.height
                // distance from the middle of the screen, in cards: size and fade follow it
                readonly property real dist: Math.abs((x + width / 2 - strip.contentX - strip.width / 2) / win.step)
                readonly property bool selected: dist < 0.5
                z: Math.round(100 - dist * 10)
                opacity: Math.max(0, Math.min(1, 1.15 - 0.3 * dist))

                Item {
                    id: card
                    anchors.centerIn: parent
                    width: win.cardW
                    height: win.cardH
                    scale: slot.dist <= 1
                        ? win.sideScale + (1 - win.sideScale) * Math.pow(1 - slot.dist, 1.35)
                        : win.sideScale * Math.pow(0.86, slot.dist - 1)
                    // slant the card around its middle
                    transform: Matrix4x4 {
                        matrix: Qt.matrix4x4(1, win.skew, 0, -win.skew * win.cardH / 2,
                                             0, 1, 0, 0,  0, 0, 1, 0,  0, 0, 0, 1)
                    }

                    Rectangle {   // the edge: gold on the selected card
                        anchors.fill: parent
                        color: Theme.bg
                        border.width: 2
                        border.color: slot.selected ? Theme.primary : Theme.border
                        antialiasing: true
                    }
                    Item {
                        anchors.fill: parent
                        anchors.margins: 3
                        clip: true
                        Image {   // slanted back, so the picture itself stays straight
                            anchors.centerIn: parent
                            width: win.cardW + win.cardH * Math.abs(win.skew) + 12
                            height: win.cardH
                            source: slot.fileUrl
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            mipmap: true
                            transform: Matrix4x4 {
                                matrix: Qt.matrix4x4(1, -win.skew, 0, win.skew * win.cardH / 2,
                                                     0, 1, 0, 0,  0, 0, 1, 0,  0, 0, 0, 1)
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: slot.selected ? win.apply(slot.index) : (strip.currentIndex = slot.index)
                    }
                }
            }
        }

        Text {
            anchors.centerIn: parent
            visible: walls.count === 0
            text: "No wallpapers found"
            color: Theme.fg
            font.family: Theme.serif
            font.pixelSize: 18
        }
    }
}
