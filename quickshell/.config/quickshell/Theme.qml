// Theme — colours, fonts and frame images for every Quickshell part of the rice.
// "pragma Singleton" = one shared instance; other files just write Theme.primary etc.
//
// Colours are read from the active theme's palette.css (the same file waybar uses), so
// there is no extra palette file to keep in sync. `elden-theme` calls
// `qs ipc call theme reload` after switching, which re-reads everything (see shell.qml).
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: theme

    // Real folder of the active theme (the "current" symlink resolved), e.g. .../golden.
    // Image paths use it, so they change - and reload - when the theme changes.
    property string dir: ""
    readonly property string frameDir: dir + "/frame"

    // Palette (filled from palette.css; these defaults are Golden, used until it's read)
    property color bg: "#0f0b08"
    property color surface: "#1c140e"
    property color surface_hi: "#2a1f15"
    property color border: "#43301c"
    property color fg: "#ecdcbc"
    property color fg_dim: "#ab9a7c"
    property color primary: "#c9a227"
    property color primary_hi: "#f0c75e"
    property color primary_dark: "#8a6d1f"
    property color accent: "#d9822b"
    property color red: "#9e2b25"
    property color red_hi: "#c94a3c"
    property color green_hi: "#a6b865"
    property color rot: "#b3302e"
    property color rot_hi: "#d04a3a"

    // Fonts (family names as fontconfig knows them)
    readonly property string serif: "Cinzel"
    readonly property string mono: "JetBrainsMono Nerd Font"

    function reload() {
        resolve.running = true;
    }

    // readlink -f: turn ~/.config/elden-theme/current into the real theme folder
    Process {
        id: resolve
        command: ["readlink", "-f", Quickshell.env("HOME") + "/.config/elden-theme/current"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                theme.dir = text.trim();
                palette.reload();
            }
        }
    }

    // palette.css: lines like "@define-color primary #c9a227;"
    FileView {
        id: palette
        path: theme.dir === "" ? "" : theme.dir + "/palette.css"
        onLoaded: {
            const re = /@define-color\s+([a-z0-9_]+)\s+(#[0-9a-fA-F]{6})/g;
            let m;
            while ((m = re.exec(text())) !== null) {
                if (m[1] in theme)
                    theme[m[1]] = m[2];
            }
        }
    }
}
