// Toasts — new notifications pop up at the top-right, under the bar, in the claw frame,
// and disappear after 15 seconds (all of them, critical ones too). Hidden toasts stay in
// the panel's notification list until dismissed.
// Click a toast: hide it and run its default action (if any). Right-click: dismiss it.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs

PanelWindow {
    id: win
    property bool hidden: false
    visible: Notifs.popups.length > 0 && !hidden
    color: "transparent"
    anchors.top: true
    anchors.right: true
    margins.top: 6
    margins.right: 20
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    implicitWidth: 360
    implicitHeight: Math.max(1, list.height)
    WlrLayershell.namespace: "elden-toast"
    WlrLayershell.layer: WlrLayer.Overlay

    Column {
        id: list
        width: parent.width
        spacing: 8

        Repeater {
            model: Notifs.popups
            Frame {
                id: toast
                required property var modelData
                readonly property var n: modelData.n
                width: list.width
                height: body.implicitHeight + padding * 2
                padding: 16

                // Same 15 s for every toast: some apps ask for a very long or no timeout
                // (and critical ones used to never time out), which left toasts stuck.
                Timer {
                    interval: 15000
                    running: true
                    onTriggered: Notifs.hidePopup(toast.modelData)
                }

                NotifBody {
                    id: body
                    width: parent.width
                    entry: toast.modelData
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: (e) => {
                        if (e.button === Qt.RightButton) { toast.n.dismiss(); return; }
                        // Hide first, so a failing action can't leave the toast on screen.
                        const n = toast.n;
                        Notifs.hidePopup(toast.modelData);
                        for (const a of n.actions)
                            if (a.identifier === "default") { a.invoke(); break; }
                    }
                }
            }
        }
    }
}
