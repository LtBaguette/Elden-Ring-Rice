// Quickshell — Elden Ring rice. Entry point: `qs` runs this file (~/.config/quickshell).
// Draws the panel that opens from waybar's centre pill, and is the notification daemon
// (toasts top-right; history on the Dashboard). Waybar stays the bar.
//
// Open/close from anywhere:   qs ipc call panel toggle      (waybar pill, SUPER+D)
// Open on a tab:              qs ipc call panel tab media   (dashboard|media|performance)
// Next tab (if it's open):    qs ipc call panel next        (SUPER+Tab)
// Notifications:              qs ipc call notifs clear | dnd
// After a theme switch:       qs ipc call theme reload      (elden-theme does this)
// Idle screen (hypridle):      qs ipc call youdied die | revive
// Wallpaper transition:       qs ipc call wallfx play ...   (~/.local/bin/elden-wallpaper does this)
// Wallpaper picker:           qs ipc call wallpaper toggle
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
        id: panel
        open: root.panelOpen
        onCloseRequested: root.panelOpen = false
    }

    IpcHandler {
        target: "panel"
        function toggle(): void { root.panelOpen = !root.panelOpen; }
        function open(): void { root.panelOpen = true; }
        function close(): void { root.panelOpen = false; }
        // open on a tab: qs ipc call panel tab dashboard|media|performance
        function tab(name: string): void {
            const i = ["dashboard", "media", "performance"].indexOf(name);
            if (i >= 0) panel.tab = i;
            root.panelOpen = true;
        }
        // next tab, back to the first after the last; does nothing while the panel is closed
        function next(): void {
            if (root.panelOpen) panel.tab = (panel.tab + 1) % 3;
        }
    }

    // qs ipc call notifs clear | dnd   (e.g. for keybinds)
    IpcHandler {
        target: "notifs"
        function clear(): void { Notifs.clearAll(); }
        function dnd(): void { Notifs.dnd = !Notifs.dnd; }
    }

    // Wallpaper transitions (has its own IpcHandler, "wallfx")
    WallpaperFx {}

    // Wallpaper picker, SUPER+W (IpcHandler "wallpaper")
    WallpaperPicker {}

    // "YOU DIED" idle screen, driven by hypridle (see hypr/hypridle.conf)
    YouDied { id: youDied }

    IpcHandler {
        target: "youdied"
        function die(): void { youDied.dead = true; }
        function revive(): void { youDied.dead = false; }
    }

    IpcHandler {
        target: "theme"
        function reload(): void { Theme.reload(); }
    }
}
