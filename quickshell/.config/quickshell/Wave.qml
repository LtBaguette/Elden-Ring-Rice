// Wave — a living wave that follows the frequencies of the sound being played: bass on the
// left, treble on the right. scripts/spectrum.py measures the sound; this file draws it as
// three soft layers. The front one follows the music closely, the ones behind lag, so
// they trail like embers. A slow drift keeps it moving in quiet passages.
// Only listens and draws while `active`; when that ends it sinks flat and stops.
import QtQuick
import Quickshell
import Quickshell.Io
import qs

Canvas {
    id: w
    property bool active: false

    // ---- Tuning ----
    property real drift: 0.05          // height of the slow swell (part of the full height)
    // back to front: how fast each layer rises / falls (per second), and its strength
    readonly property var layers: [
        { rise: 7,  fall: 2.2, fill: 0.10, line: 0.25, color: Theme.accent },
        { rise: 14, fall: 4,   fill: 0.16, line: 0.45, color: Theme.primary },
        { rise: 32, fall: 9,   fill: 0.30, line: 1.0,  color: Theme.primary_hi }
    ]

    property var target: []            // newest line from spectrum.py, 0..1
    property var levels: [[], [], []]  // what each layer shows now
    property real swell: 0             // 0 = flat and hidden, 1 = awake
    property real clock: 0
    opacity: Math.min(1, swell * 2)

    Process {
        running: w.active
        command: ["python3", Quickshell.shellDir + "/scripts/spectrum.py"]
        stdout: SplitParser { onRead: line => w.target = line.split(" ").map(v => v / 1000) }
    }

    FrameAnimation {
        running: w.active || w.swell > 0.002
        onTriggered: {
            const dt = Math.min(0.1, frameTime);
            w.clock += dt;
            w.swell += ((w.active ? 1 : 0) - w.swell) * (1 - Math.exp(-dt * 4));
            for (let l = 0; l < w.layers.length; l++) {
                const now = w.levels[l], up = 1 - Math.exp(-dt * w.layers[l].rise),
                      down = 1 - Math.exp(-dt * w.layers[l].fall);
                for (let i = 0; i < w.target.length; i++) {
                    const old = now[i] || 0, goal = w.active ? w.target[i] : 0;
                    now[i] = old + (goal - old) * (goal > old ? up : down);
                }
            }
            w.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const n = target.length;
        if (n < 2) return;
        for (let l = 0; l < layers.length; l++) {
            const layer = layers[l], now = levels[l], c = layer.color;
            const ys = [];
            for (let i = 0; i < n; i++) {
                // soften each point with its neighbours, so it's a wave and not spikes
                const a = now[Math.max(0, i - 1)], b = now[i], d = now[Math.min(n - 1, i + 1)];
                const t = i / (n - 1);
                const sway = 0.5 + 0.25 * Math.sin(t * 9 - clock * 1.7 + l * 2)
                                 + 0.25 * Math.sin(t * 17 + clock * 1.1 + l);
                const ends = Math.min(1, Math.sin(Math.PI * t) * 3);    // meets the bar at both ends
                const v = ((a + 2 * b + d) / 4 * (1 - drift) + sway * drift) * ends * swell;
                ys.push(height - 1 - v * (height - 4));
            }
            // smooth curve: through the middle between each two points
            const step = width / (n - 1);
            const curve = () => {
                ctx.beginPath();
                ctx.moveTo(0, ys[0]);
                for (let i = 1; i < n - 1; i++)
                    ctx.quadraticCurveTo(i * step, ys[i], (i + 0.5) * step, (ys[i] + ys[i + 1]) / 2);
                ctx.lineTo(width, ys[n - 1]);
            };
            curve();
            ctx.lineTo(width, height);
            ctx.lineTo(0, height);
            ctx.closePath();
            const g = ctx.createLinearGradient(0, 0, 0, height);
            g.addColorStop(0, Qt.rgba(c.r, c.g, c.b, layer.fill * 1.6));
            g.addColorStop(1, Qt.rgba(c.r, c.g, c.b, layer.fill * 0.3));
            ctx.fillStyle = g;
            ctx.fill();
            curve();
            ctx.strokeStyle = Qt.rgba(c.r, c.g, c.b, layer.line);
            ctx.lineWidth = 1.5;
            ctx.stroke();
        }
    }
}
