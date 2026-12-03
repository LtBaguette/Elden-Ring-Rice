// Notifs — Quickshell is the notification daemon (it receives what apps send with
// libnotify / notify-send). dunst is masked so it can't start and take over:
//   undo with: systemctl --user unmask dunst
// `history`: everything received (newest first), until dismissed.
// `popups`:  what the toasts (Toasts.qml) are showing right now.
// `dnd`:     Do Not Disturb — notifications are still kept, but no toasts pop up.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root
    property var history: []   // [{ n: Notification, time: Date }]
    property var popups: []    // same objects, while their toast is visible
    property bool dnd: false

    function remove(entry) {
        history = history.filter(e => e !== entry);
        popups = popups.filter(e => e !== entry);
    }
    function hidePopup(entry) {
        popups = popups.filter(e => e !== entry);
    }
    function clearAll() {
        for (const e of history.slice())
            e.n.dismiss();
    }

    NotificationServer {
        keepOnReload: true          // don't lose notifications when the config reloads
        actionsSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: (n) => {
            n.tracked = true;       // keep it (otherwise it's dropped immediately)
            const entry = { n: n, time: new Date() };
            root.history = [entry].concat(root.history);
            if (!root.dnd)
                root.popups = [entry].concat(root.popups).slice(0, 4);
            n.closed.connect(() => root.remove(entry));
        }
    }
}
