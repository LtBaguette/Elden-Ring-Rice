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
    property var history: []   // [{ id: number, n: Notification, time: Date }]
    property var popups: []    // same entries, while their toast is visible
    property bool dnd: false
    property int nextId: 0

    // Entries are matched by `id`, not by object: a Repeater's modelData is a copy of the
    // entry, so `e !== entry` was always true and toasts never went away.
    function remove(entry) {
        history = history.filter(e => e.id !== entry.id);
        popups = popups.filter(e => e.id !== entry.id);
    }
    function hidePopup(entry) {
        popups = popups.filter(e => e.id !== entry.id);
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
            const entry = { id: root.nextId++, n: n, time: new Date() };
            root.history = [entry].concat(root.history);
            if (!root.dnd)
                root.popups = [entry].concat(root.popups).slice(0, 4);
            n.closed.connect(() => root.remove(entry));
        }
    }
}
