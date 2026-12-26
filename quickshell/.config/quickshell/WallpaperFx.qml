// WallpaperFx - wallpaper transitions drawn by Quickshell instead of awww.
//
// Adapted from pocket-dots by Diego Malagrida (https://github.com/diegoMalagrida/pocket-dots),
// GPL-3.0 (see LICENSES/GPL-3.0.txt). Changed for this rice: theme colours, HiDPI, names.
//
//   outline   the new wallpaper has a character: a thin line draws its outline, it
//             fills in, and the rest of the picture spreads out of it.
//   spread    any other wallpaper: colonies of small square cells eat through the old one.
//
// How it hands over with awww (awww stays the real wallpaper; this layer only exists
// during the change, above awww and below the windows):
//   1. load both pictures and the maps made by ~/.local/bin/elden-wallfx
//   2. fade in over awww - at t=0 the effect IS the old wallpaper, so nobody sees it
//   3. switch awww underneath, instantly
//   4. the effect ends on the new picture, which awww now shows too; fade out
// If anything fails to load within 2.5 s, awww changes by itself with a plain fade.
//
// Called by ~/.local/bin/elden-wallpaper:
//   qs ipc call wallfx play OLD NEW outline|spread MAP LINE
// Speed: msOutline / msSpread below. Last run's smoothness: qs ipc call wallfx stats
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

Scope {
    id: root

    // ─── test hooks: a second qs on a headless output, without awww ───
    readonly property string onlyScreen: Quickshell.env("WALLFX_ONLY") || ""
    readonly property bool dry: Quickshell.env("WALLFX_DRY") === "1"

    // ─── tuning ───
    property int msSpread: 1800
    property int msOutline: 2000
    property int msFade: 130          // hand-over between two renders of the same picture: invisible
    property real glow: 0.9            // strength of the light on the spreading edge
    property real lineW: 1.5          // thickness of the drawn outline

    // ─── one change ───
    property string oldPath: ""
    property string newPath: ""
    property string kind: "spread"
    property string fieldPath: ""
    property string linePath: ""
    property bool autoGo: true
    // idle → loading → run (→ held, until awww has switched) → fadeout → idle;
    // in the lab (dry) loading → ready, held there until `go`.
    property string phase: "idle"
    property real t: 0
    property real fade: 0
    property bool swapped: false
    property int gen: 0               // one per change: late news from an older one is ignored
    property int swapGen: -1
    // Captured from the new palette when the change starts: the spreadn's
    // burning edge (its most vivid colour) and the outline's line (its
    // lightest tone).
    property color ember: "orange"
    property color ink: "white"
    property real seed: 0
    property int readyCount: 0
    readonly property int screenCount: screens.instances.length
    readonly property bool active: phase !== "idle"
    // file:// address of a path; escapes characters like # and % in file names
    function url(p) { return "file://" + p.split("/").map(encodeURIComponent).join("/") }
    function lifted(c) {
        // A palette colour can be dark; the burning edge has to light up.
        return Qt.hsla(c.hslHue, Math.max(c.hslSaturation, 0.55),
                       Math.min(Math.max(c.hslLightness, 0.62), 0.82), 1)
    }

    function prepare(o, n, k, f, l, go) {
        if (root.active) root.finish()
        root.oldPath = o; root.newPath = n
        root.kind = k === "outline" ? "outline" : "spread"
        root.fieldPath = f; root.linePath = l || f
        root.autoGo = go
        root.t = 0; root.fade = 0; root.readyCount = 0; root.swapped = false
        root.gen++
        root.phase = "loading"
        watchdog.restart()
    }
    function screenReady() {
        if (root.phase !== "loading") return
        root.readyCount++
        if (root.readyCount < root.screenCount) return
        watchdog.stop()
        if (root.dry) { root.fade = 1; root.phase = "ready"; if (root.autoGo) root.go(); return }
        root.go()
    }
    function go() {
        if (root.phase !== "ready" && root.phase !== "loading") return
        // Copied now, not bound, so a theme switch can't change them halfway.
        root.ember = root.lifted(Theme.primary_hi)   // burning edge of the cells
        root.ink = root.lifted(Theme.primary_hi)     // the outline's line
        root.seed = Math.random() * 100
        root.phase = "run"
        run.duration = root.kind === "outline" ? root.msOutline : root.msSpread
        run.restart()
        if (!root.dry) fadeIn.restart()
    }
    // Uncover only when the transition has ended AND awww shows the new one.
    function maybeFinish() {
        if (root.dry) { if (!run.running) root.phase = "done"; return }
        if (run.running) return
        if (!root.swapped) { root.phase = "held"; watchdog.restart(); return }
        root.phase = "fadeout"
        fadeOut.restart()
    }
    // In the lab (WALLFX_ONLY) awww may only touch that output: the others are
    // the real desktop.
    function awwwImg(path, extra) {
        return ["awww", "img", path].concat(root.onlyScreen ? ["--outputs", root.onlyScreen] : [], extra)
    }
    function swap() {
        root.swapGen = root.gen
        awww.command = root.awwwImg(root.newPath, ["--transition-type", "none"])
        awww.running = true
    }
    function finish() {
        fadeIn.stop(); run.stop(); fadeOut.stop(); watchdog.stop(); settle.stop()
        root.phase = "idle"; root.fade = 0; root.t = 0
        root.oldPath = ""; root.newPath = ""; root.fieldPath = ""; root.linePath = ""
    }

    NumberAnimation { id: fadeIn; target: root; property: "fade"; from: 0; to: 1
        duration: root.msFade; easing.type: Easing.OutQuad
        onFinished: root.swap() }
    // `t` is TIME, so it runs linear; each phase eases its own stretch in the
    // shader with the motion language's curves.
    NumberAnimation { id: run; target: root; property: "t"; from: 0; to: 1
        easing.type: Easing.Linear
        onFinished: root.maybeFinish() }
    // How smoothly the last transition ran: `qs ipc call wallfx stats`.
    property int statFrames: 0
    property real statWorst: 0
    property string lastStats: ""
    FrameAnimation {
        running: root.phase === "run"
        onRunningChanged: if (running) { root.statFrames = 0; root.statWorst = 0 }
                          else if (root.statFrames > 0)
                              root.lastStats = root.kind + ": " + root.statFrames + " frames in "
                                  + run.duration + " ms (" + Math.round(root.statFrames * 1000 / run.duration)
                                  + " fps), slowest " + Math.round(root.statWorst * 1000) + " ms"
        onTriggered: { root.statFrames++; if (root.statFrames > 2) root.statWorst = Math.max(root.statWorst, frameTime) }
    }

    NumberAnimation { id: fadeOut; target: root; property: "fade"; from: 1; to: 0
        duration: root.msFade; easing.type: Easing.OutQuad
        onFinished: root.finish() }

    Process {
        id: awww
        // If awww did not switch, uncovering would bring the OLD one back at the
        // end: better to stop here and let awww try on its own.
        // An awww from a change that has since been replaced is left to finish
        // on its own: killing it, or reacting to it, would cut the new one.
        onExited: (code) => {
            if (root.swapGen !== root.gen) return
            if (code === 0) { settle.restart(); return }
            const n = root.newPath
            root.finish()
            Quickshell.execDetached(root.awwwImg(n, ["--transition-type", "fade", "--transition-duration", "0.5"]))
        }
    }
    // awww has the new image; give it two frames to present it before anything
    // can uncover it.
    Timer { id: settle; interval: 40; onTriggered: { root.swapped = true; root.maybeFinish() } }

    // Two ways to get stuck, two ways out: the images never load (awww changes
    // on its own), or awww never answers (the layer, already showing the new
    // wallpaper, steps aside anyway instead of staying on top for good).
    Timer {
        id: watchdog; interval: 2500
        onTriggered: {
            const n = root.newPath, loading = root.phase === "loading"
            root.finish()
            if (loading && !root.dry && n)
                Quickshell.execDetached(root.awwwImg(n, ["--transition-type", "fade", "--transition-duration", "0.5"]))
        }
    }

    IpcHandler {
        target: "wallfx"
        function play(oldImg: string, newImg: string, kind: string, field: string, line: string): string {
            root.prepare(oldImg, newImg, kind, field, line, true); return "ok"
        }
        // For tests: load and hold the first frame; `go` starts it.
        function prepare(oldImg: string, newImg: string, kind: string, field: string, line: string): string {
            root.prepare(oldImg, newImg, kind, field, line, false); return "ok"
        }
        function go(): string { root.go(); return root.phase }
        function state(): string { return root.phase }
        function stats(): string { return root.lastStats }
        function stop(): string { root.finish(); return "ok" }
        function tune(key: string, value: string): string {
            root[key] = Number(value)
            return key + "=" + root[key]
        }
    }

    Variants {
        id: screens
        model: Quickshell.screens.filter(s => !root.onlyScreen || s.name === root.onlyScreen)

        PanelWindow {
            id: win
            required property var modelData
            // real pixels per logical pixel (1.5 here): without it the pictures load too small and blurry
            readonly property real dpr: modelData.devicePixelRatio
            screen: modelData
            visible: root.active
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            mask: Region {}                       // clicks go through to the desktop
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "elden-wallfx"

            readonly property bool loaded: oldImg.status === Image.Ready && newImg.status === Image.Ready
                && fieldImg.status === Image.Ready && lineImg.status === Image.Ready
            onLoadedChanged: if (loaded) root.screenReady()

            // Decoded at the size of the screen (covering it), not at the size
            // of the file: a 6 MB wallpaper does not need 24 MB of texture.
            Image { id: oldImg; visible: false; asynchronous: true; cache: false
                source: root.oldPath ? root.url(root.oldPath) : ""
                sourceSize: Qt.size(win.width * win.dpr, win.height * win.dpr); fillMode: Image.PreserveAspectCrop }
            Image { id: newImg; visible: false; asynchronous: true; cache: false
                source: root.newPath ? root.url(root.newPath) : ""
                sourceSize: Qt.size(win.width * win.dpr, win.height * win.dpr); fillMode: Image.PreserveAspectCrop }
            // The maps hold numbers, not colours: spreadn's are read texel by
            // texel (no filtering), the outline's are interpolated on purpose.
            Image { id: fieldImg; visible: false; asynchronous: true; cache: false
                smooth: root.kind === "outline"
                source: root.fieldPath ? root.url(root.fieldPath) : "" }
            Image { id: lineImg; visible: false; asynchronous: true; cache: false
                source: root.linePath ? root.url(root.linePath) : "" }

            // awww's "crop": scale to cover the screen, centred.
            function crop(img) {
                const iw = Math.max(img.implicitWidth, 1), ih = Math.max(img.implicitHeight, 1)
                const s = Math.max(win.width / iw, win.height / ih)
                const w = win.width / (iw * s), h = win.height / (ih * s)
                return Qt.vector4d((1 - w) / 2, (1 - h) / 2, w, h)
            }

            ShaderEffect {
                anchors.fill: parent
                visible: win.loaded
                opacity: root.fade
                property var oldTex: oldImg
                property var newTex: newImg
                property var fieldTex: fieldImg
                property var lineTex: lineImg
                property real t: root.t
                property real mode: root.kind === "outline" ? 1 : 0
                property real sw: win.width
                property real sh: win.height
                property real fw: Math.max(fieldImg.implicitWidth, 1)
                property real fh: Math.max(fieldImg.implicitHeight, 1)
                property real lw: Math.max(lineImg.implicitWidth, 1)
                property real lh: Math.max(lineImg.implicitHeight, 1)
                property real glow: root.glow
                property real lineW: root.lineW
                property real sdRange: 16
                property real seed: root.seed
                property vector4d cropOld: win.crop(oldImg)
                property vector4d cropNew: win.crop(newImg)
                property color ember: root.ember
                property color ink: root.ink
                fragmentShader: Qt.resolvedUrl("shaders/wallfx.frag.qsb")
            }
        }
    }
}
