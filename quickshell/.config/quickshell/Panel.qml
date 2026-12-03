// Panel — the framed window that drops down under waybar's centre pill.
// It's a "layer-shell" surface (like waybar and rofi): it floats above windows and
// doesn't take space from them. Tabs and their pages are added inside the Frame.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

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

    Frame {
        id: frame
        anchors.fill: parent
        padding: 22

        focus: true
        Keys.onEscapePressed: panel.closeRequested()

        Text {
            anchors.centerIn: parent
            text: "Dashboard"
            color: Theme.primary_hi
            font.family: Theme.serif
            font.pixelSize: 22
            font.weight: Font.Bold
        }
    }
}
