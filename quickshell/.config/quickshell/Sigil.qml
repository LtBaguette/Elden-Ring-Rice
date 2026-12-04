// Sigil — the big engraved rune circle (frame/sigil.png), drawn faintly and turning very
// slowly, like the golden circles behind the game's menus. Only turns while visible.
import QtQuick
import qs

Image {
    id: s
    property real strength: 0.07      // how visible (opacity)
    property int turnSeconds: 240     // one full turn; 0 = still
    source: Theme.dir === "" ? "" : "file://" + Theme.frameDir + "/sigil.png"
    opacity: strength
    smooth: true; mipmap: true
    fillMode: Image.PreserveAspectFit

    RotationAnimator on rotation {
        from: 0; to: 360
        duration: s.turnSeconds * 1000
        loops: Animation.Infinite
        running: s.visible && s.turnSeconds > 0
    }
}
