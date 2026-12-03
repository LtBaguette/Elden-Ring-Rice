// Quickshell — Elden Ring rice. Entry point: `qs` runs this file (~/.config/quickshell).
// Draws the panel that opens from waybar's centre pill. Waybar stays the bar.
//
// Open/close from anywhere:   qs ipc call panel toggle      (waybar pill, SUPER+D)
// After a theme switch:       qs ipc call theme reload      (elden-theme does this)
// Debug: run `qs` in a terminal to see errors; it reloads by itself when a file is saved.
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root
    property bool panelOpen: false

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

    IpcHandler {
        target: "theme"
        function reload(): void { Theme.reload(); }
    }
}
