// Sliders — volume and screen brightness (moved here from the waybar's right pill).
// Volume: PipeWire's default output, via Quickshell's built-in PipeWire support.
//   Right-click the volume bar to mute/unmute.
// Brightness: read from /sys/class/backlight, set with brightnessctl.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs

Card {
    id: card
    readonly property var sink: Pipewire.defaultAudioSink
    property real brightness: 0

    // PipeWire only fills in a device's details (volume...) while something "tracks" it
    PwObjectTracker { objects: [card.sink] }

    Row {
        anchors.fill: parent
        spacing: 0
        VBar {
            width: parent.width / 2; height: parent.height
            icon: card.sink && card.sink.audio && card.sink.audio.muted ? "󰝟" : "󰕾"
            value: card.sink && card.sink.audio ? card.sink.audio.volume : 0
            dim: card.sink && card.sink.audio ? card.sink.audio.muted : true
            onMoved: (v) => { if (card.sink && card.sink.audio) card.sink.audio.volume = v; }
            onRightClicked: { if (card.sink && card.sink.audio) card.sink.audio.muted = !card.sink.audio.muted; }
        }
        VBar {
            width: parent.width / 2; height: parent.height
            icon: "󰃠"
            value: card.brightness
            onMoved: (v) => {
                card.brightness = v;
                setBright.command = ["brightnessctl", "-q", "set", Math.max(1, Math.round(v * 100)) + "%"];
                setBright.running = true;
            }
        }
    }

    Process { id: setBright }

    // Brightness can also change from the keyboard keys, so re-read it every second
    // (only while the panel is open: this card isn't running otherwise).
    FileView { id: cur; path: "/sys/class/backlight/intel_backlight/brightness" }
    FileView { id: max; path: "/sys/class/backlight/intel_backlight/max_brightness" }
    Timer {
        interval: 1000; running: card.visible; repeat: true; triggeredOnStart: true
        onTriggered: {
            cur.reload(); max.reload();
            const c = parseInt(cur.text()), m = parseInt(max.text());
            if (m > 0) card.brightness = c / m;
        }
    }
}
