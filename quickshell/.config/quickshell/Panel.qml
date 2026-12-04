// Panel — grows out of waybar's centre pill, "transformer" style:
//   open : a frame the size of the pill appears on top of it, extends sideways into the
//          tab bar, then the body drops down like a trapdoor (with a small thud).
//   close: the body lifts back up, then the bar shrinks back into the pill.
// It's a "layer-shell" surface (like waybar and rofi): it floats above windows and
// doesn't take space from them. Hyprland's own layer animation is off for it
// (layer rule in hypr/animations.lua) because the motion is drawn here.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs
import qs.tabs

PanelWindow {
    id: panel
    property bool open: false
    signal closeRequested()

    // ---- Sizes (logical pixels) ------------------------------------------------------
    readonly property int fullW: 880
    readonly property int fullH: 443    // pages keep the same size as before (836x367)
    readonly property int barH: 44     // waybar's height = the pill's height = our tab bar

    // Width of waybar's centre pill. Waybar can't tell us, so measure the same text with the
    // same font: the focused window's title (max 48 chars, like waybar's max-length) in
    // Cinzel 14px semi-bold, 1px letter spacing, + 27px of frame/padding (measured against
    // the real pill in screenshots). No window = no pill: start from a small square.
    readonly property var activeWin: Hyprland.activeToplevel
    readonly property bool hasPill: activeWin !== null && activeWin.workspace === Hyprland.focusedWorkspace
                                    && (activeWin.title ?? "") !== ""
    readonly property string pillText: {
        const t = hasPill ? activeWin.title : "";
        return t.length > 48 ? t.slice(0, 47) + "…" : t;
    }
    TextMetrics {
        id: pillMetrics
        text: panel.pillText
        font.family: Theme.serif
        font.pixelSize: 14
        font.weight: Font.DemiBold
        font.letterSpacing: 1
    }
    readonly property real pillW: hasPill ? Math.min(fullW, pillMetrics.advanceWidth + 27) : barH

    // Current size of the drawn shape (animated). Starts as the pill.
    property real shapeW: pillW
    property real shapeH: barH
    property bool shown: false       // window mapped: true from open until the close motion ends

    visible: shown
    color: "transparent"

    // Top-centre, at the same height as waybar (covering the pill), ignoring its space
    anchors.top: true
    margins.top: 8
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    implicitWidth: fullW
    implicitHeight: fullH

    WlrLayershell.namespace: "elden-panel"      // name used by Hyprland layer rules (blur, no anim)
    WlrLayershell.layer: WlrLayer.Overlay       // above waybar, so it can cover the pill
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand   // so Esc reaches us

    // Only the drawn frame takes clicks; the see-through rest of the window lets them through
    mask: Region { item: frame }

    // Clicking anywhere outside the panel closes it
    HyprlandFocusGrab {
        windows: [panel]
        active: panel.open && panel.shown
        onCleared: panel.closeRequested()
    }

    property int tab: 0    // 0 Dashboard, 1 Media, 2 Performance

    // ---- Motion ------------------------------------------------------------------------
    // Curves are cubic beziers like Hyprland's (x1, y1, x2, y2, 1, 1):
    readonly property var drag:     [0.7, 0.0, 0.2, 1.0, 1, 1]    // heavy start, firm stop
    readonly property var lift:     [0.5, 0.0, 0.75, 0.0, 1, 1]   // slow start, speeding up

    onOpenChanged: {
        if (open) {
            closing.stop();
            if (!shown) { shapeW = pillW; shapeH = barH; }
            shown = true;
            frame.forceActiveFocus();
            opening.start();
        } else {
            opening.stop();
            closing.start();
        }
    }

    SequentialAnimation {
        id: opening
        // 1. extend sideways into the full-width tab bar
        NumberAnimation { target: panel; property: "shapeW"; to: panel.fullW; duration: 280
                          easing.type: Easing.BezierSpline; easing.bezierCurve: panel.drag }
        // 2. trapdoor: drop down, overshoot a little, settle (the thud)
        NumberAnimation { target: panel; property: "shapeH"; to: panel.fullH; duration: 420
                          easing.type: Easing.OutBack; easing.overshoot: 0.9 }
    }
    SequentialAnimation {
        id: closing
        // 1. lift the body back up
        NumberAnimation { target: panel; property: "shapeH"; to: panel.barH; duration: 260
                          easing.type: Easing.BezierSpline; easing.bezierCurve: panel.lift }
        // 2. retract into the pill
        NumberAnimation { target: panel; property: "shapeW"; to: panel.pillW; duration: 220
                          easing.type: Easing.BezierSpline; easing.bezierCurve: panel.drag }
        ScriptAction { script: panel.shown = false }
    }

    Frame {
        id: frame
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: panel.shapeW
        height: panel.shapeH
        padding: 0

        focus: true
        Keys.onEscapePressed: panel.closeRequested()

        // Contents are laid out at full size and clipped by the growing frame, so the
        // tabs are uncovered as the bar widens and the pages as the body drops.
        Item {
            anchors.fill: parent
            anchors.margins: 3          // stay inside the frame's border lines
            clip: true

            Item {
                id: content
                width: panel.fullW - 6
                height: panel.fullH - 6
                anchors.horizontalCenter: parent.horizontalCenter
                // tab names fade in during the second half of the sideways extension
                readonly property real widen: (panel.shapeW - panel.pillW) / Math.max(1, panel.fullW - panel.pillW)

                // ---- Tab bar ---------------------------------------------------------------
                // Like a selected workspace in waybar: the active tab gets bright text, a gold
                // line under it and a warm glow rising from that line.
                Row {
                    id: tabs
                    x: 19
                    width: parent.width - 38
                    height: panel.barH - 6
                    opacity: Math.max(0, content.widen * 2 - 1)
                    Repeater {
                        model: [["󰕮", "Dashboard"], ["󰝚", "Media"], ["󰓅", "Performance"]]
                        Item {
                            id: tabItem
                            required property var modelData
                            required property int index
                            readonly property bool active: panel.tab === index
                            width: tabs.width / 3
                            height: tabs.height

                            Rectangle {   // glow
                                anchors.fill: parent
                                visible: tabItem.active
                                gradient: Gradient {
                                    GradientStop { position: 0; color: "transparent" }
                                    GradientStop { position: 1; color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.22) }
                                }
                            }
                            Rectangle {   // gold line
                                anchors.bottom: parent.bottom
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: parent.width * 0.6
                                height: 2
                                color: Theme.primary
                                visible: tabItem.active
                            }
                            Image {   // knot sitting on the gold line
                                visible: tabItem.active
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.verticalCenter: parent.bottom
                                anchors.verticalCenterOffset: -1
                                width: 60; height: 12
                                source: Theme.dir === "" ? "" : "file://" + Theme.frameDir + "/knot.png"
                                smooth: true; mipmap: true
                            }
                            Rectangle {   // small diamond between tabs
                                visible: tabItem.index > 0
                                anchors.verticalCenter: parent.verticalCenter
                                x: -width / 2
                                width: 6; height: 6
                                rotation: 45
                                color: Theme.primary_dark
                            }
                            Image {   // flourishes either side of the active tab's name
                                visible: tabItem.active
                                anchors.right: tabLabel.left; anchors.rightMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                width: 29; height: 12
                                source: Theme.dir === "" ? "" : "file://" + Theme.frameDir + "/fleuron.png"
                                mirror: true
                                smooth: true; mipmap: true
                            }
                            Image {
                                visible: tabItem.active
                                anchors.left: tabLabel.right; anchors.leftMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                width: 29; height: 12
                                source: Theme.dir === "" ? "" : "file://" + Theme.frameDir + "/fleuron.png"
                                smooth: true; mipmap: true
                            }
                            Row {
                                id: tabLabel
                                anchors.centerIn: parent
                                spacing: 10
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: tabItem.modelData[0]
                                    color: tabItem.active ? Theme.primary_hi : mouse.containsMouse ? Theme.fg : Theme.fg_dim
                                    font.family: Theme.mono
                                    font.pixelSize: 18
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: tabItem.modelData[1]
                                    color: tabItem.active ? Theme.primary_hi : mouse.containsMouse ? Theme.fg : Theme.fg_dim
                                    font.family: Theme.serif
                                    font.pixelSize: 16
                                    font.weight: Font.Bold
                                }
                            }
                            MouseArea {
                                id: mouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: panel.tab = tabItem.index
                            }
                        }
                    }
                }
                // thin dark-gold line under the whole tab bar
                Rectangle {
                    id: rule
                    anchors.top: tabs.bottom
                    x: 19
                    width: parent.width - 38
                    height: 1
                    gradient: Gradient {   // fades out towards both ends
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "transparent" }
                        GradientStop { position: 0.15; color: Theme.primary_dark }
                        GradientStop { position: 0.85; color: Theme.primary_dark }
                        GradientStop { position: 1; color: "transparent" }
                    }
                }

                // Big rune circle behind all pages, turning very slowly (Sigil.qml)
                Sigil {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: panel.barH + 10
                    width: 520; height: 520
                    strength: 0.05
                    visible: panel.shown && panel.tab !== 1    // Media has its own
                }

                // ---- Pages -------------------------------------------------------------------
                Item {
                    anchors.top: rule.bottom
                    anchors.topMargin: 12
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 19
                    anchors.rightMargin: 19
                    anchors.bottomMargin: 19

                    Dashboard { anchors.fill: parent; visible: panel.tab === 0 }
                    Media { anchors.fill: parent; visible: panel.tab === 1 }
                    Performance { anchors.fill: parent; visible: panel.tab === 2 }
                }
            }
        }
    }
}
