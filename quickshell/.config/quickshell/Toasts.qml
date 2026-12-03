// Toasts — new notifications pop up at the top-right, under the bar, in the claw frame,
// and disappear after a few seconds (critical ones stay until clicked).
// Click a toast: run its default action (if any) and hide it. Right-click: dismiss it.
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

                Timer {
                    interval: toast.n.expireTimeout > 0 ? toast.n.expireTimeout : 5000
                    running: toast.n.urgency !== NotificationUrgency.Critical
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
                        const def = toast.n.actions.find(a => a.identifier === "default");
                        if (def) def.invoke();
                        Notifs.hidePopup(toast.modelData);
                    }
                }
            }
        }
    }
}
