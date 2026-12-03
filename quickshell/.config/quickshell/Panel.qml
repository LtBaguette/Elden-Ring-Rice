// Panel — the framed window that drops down under waybar's centre pill.
// It's a "layer-shell" surface (like waybar and rofi): it floats above windows and
// doesn't take space from them. Tabs and their pages are added inside the Frame.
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

    visible: open
    color: "transparent"

    // Top-centre of the screen, just under the bar (the bar reserves its own space)
    anchors.top: true
    margins.top: 6
    exclusionMode: ExclusionMode.Normal   // respect waybar's space, reserve none ourselves
    exclusiveZone: 0
    implicitWidth: 880
    implicitHeight: 470

    WlrLayershell.namespace: "elden-panel"      // name used by Hyprland layer rules (blur)
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand   // so Esc reaches us

    // Clicking anywhere outside the panel closes it
    HyprlandFocusGrab {
        windows: [panel]
        active: panel.visible
        onCleared: panel.closeRequested()
    }

    property int tab: 0    // 0 Dashboard, 1 Media, 2 Performance

    Frame {
        id: frame
        anchors.fill: parent
        padding: 22

        focus: true
        Keys.onEscapePressed: panel.closeRequested()

        // ---- Tab bar ---------------------------------------------------------------
        // Like a selected workspace in waybar: the active tab gets bright text, a gold
        // line under it and a warm glow rising from that line.
        Row {
            id: tabs
            width: parent.width
            height: 46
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
                    Row {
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
            width: parent.width
            height: 1
            color: Theme.primary_dark
        }

        // ---- Pages -------------------------------------------------------------------
        Item {
            anchors.top: rule.bottom
            anchors.topMargin: 12
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom

            Dashboard { anchors.fill: parent; visible: panel.tab === 0 }
            Media { anchors.fill: parent; visible: panel.tab === 1 }
            Text {
                anchors.centerIn: parent
                visible: panel.tab === 2
                text: "Performance — coming in step 5"
                color: Theme.fg_dim
                font.family: Theme.serif
                font.pixelSize: 16
            }
        }
    }
}
