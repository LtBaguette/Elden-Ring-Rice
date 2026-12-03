// Quickshell — Elden Ring rice. Entry point: `qs` runs this file (~/.config/quickshell).
// Draws the panel that opens from waybar's centre pill, and is the notification daemon
// (toasts top-right; history on the Dashboard). Waybar stays the bar.
//
// Open/close from anywhere:   qs ipc call panel toggle      (waybar pill, SUPER+D)
// Notifications:              qs ipc call notifs clear | dnd
// After a theme switch:       qs ipc call theme reload      (elden-theme does this)
// Debug: run `qs` in a terminal to see errors; it reloads by itself when a file is saved.
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root
    property bool panelOpen: false

    // toasts are hidden while the panel is open (its Dashboard card lists them anyway)
    Toasts { hidden: root.panelOpen }

    Panel {
        open: root.panelOpen
        onCloseRequested: root.panelOpen = false
    }

    IpcHandler {
        target: "panel"
        function toggle(): void { root.panelOpen = !root.panelOpen; }
        function open(): void { root.panelOpen = true; }
        function close(): void { root.panelOpen = false; }
    }

    // qs ipc call notifs clear | dnd   (e.g. for keybinds)
    IpcHandler {
        target: "notifs"
        function clear(): void { Notifs.clearAll(); }
        function dnd(): void { Notifs.dnd = !Notifs.dnd; }
    }

    IpcHandler {
        target: "theme"
        function reload(): void { Theme.reload(); }
    }
}
