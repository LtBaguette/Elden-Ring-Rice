// Performance tab — CPU, memory, CPU temperature, disk, battery and power profile.
// Readings come straight from the kernel (/proc, /sys) every 2 seconds, and only
// while this tab is visible, so the panel costs nothing when closed.
//   CPU %: from /proc/stat (time spent busy vs. idle since the last reading)
//   Memory: /proc/meminfo (MemTotal - MemAvailable = really in use)
//   Temp: the CPU package sensor (x86_pkg_temp) in /sys/class/thermal
//   Disk: `df` for the / partition
//   Battery + power profile: UPower and power-profiles-daemon (via Quickshell)
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs

Item {
    id: page
    readonly property int gap: 10
    readonly property int row1H: 196

    property real cpu: 0
    property int threads: 0
    property var cpuHist: []
    property var lastStat: null
    property real memUsed: 0
    property real memTotal: 1
    property var memHist: []
    property real temp: 0
    property var tempHist: []
    property string tempPath: ""
    property real diskUsed: 0
    property real diskSize: 1

    function push(arr, v) { const a = arr.concat([v]); return a.length > 60 ? a.slice(a.length - 60) : a; }
    function gib(kib) { return (kib / 1048576).toFixed(1); }

    // ---- Readers ----------------------------------------------------------------------
    FileView { id: stat; path: "/proc/stat" }
    FileView { id: meminfo; path: "/proc/meminfo" }
    FileView { id: tempFile; path: page.tempPath }

    // Find the CPU package sensor once (its zone number differs between machines)
    Process {
        running: true
        command: ["sh", "-c", "for z in /sys/class/thermal/thermal_zone*; do [ \"$(cat $z/type)\" = x86_pkg_temp ] && echo $z/temp && break; done"]
        stdout: StdioCollector { onStreamFinished: page.tempPath = text.trim() }
    }
    Process {
        id: df
        command: ["df", "-B1", "--output=size,used", "/"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split("\n")[1].trim().split(/\s+/);
                page.diskSize = parseFloat(f[0]); page.diskUsed = parseFloat(f[1]);
            }
        }
    }

    Timer {
        interval: 2000
        running: page.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            // CPU: first line "cpu user nice system idle iowait irq softirq steal ..."
            stat.reload();
            page.threads = (stat.text().match(/^cpu\d+ /gm) || []).length;
            const f = stat.text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const idle = f[3] + f[4], total = f.reduce((a, b) => a + b, 0);
            if (page.lastStat) {
                const dt = total - page.lastStat.total, di = idle - page.lastStat.idle;
                page.cpu = dt > 0 ? 1 - di / dt : 0;
                page.cpuHist = page.push(page.cpuHist, page.cpu);
            }
            page.lastStat = { total: total, idle: idle };

            meminfo.reload();
            const m = meminfo.text();
            const kib = (k) => parseFloat((m.match(new RegExp("^" + k + ":\\s+(\\d+)", "m")) || [0, 0])[1]);
            page.memTotal = kib("MemTotal");
            page.memUsed = page.memTotal - kib("MemAvailable");
            page.memHist = page.push(page.memHist, page.memUsed / page.memTotal);

            if (page.tempPath !== "") {
                tempFile.reload();
                page.temp = parseFloat(tempFile.text()) / 1000;
                page.tempHist = page.push(page.tempHist, Math.min(1, page.temp / 100));
            }
        }
    }
    Timer {   // disk usage changes slowly
        interval: 60000; running: page.visible; repeat: true; triggeredOnStart: true
        onTriggered: df.running = true
    }

    // ---- Row 1: four readings -----------------------------------------------------------
    Row {
        id: row1
        width: parent.width
        height: page.row1H
        spacing: page.gap
        readonly property real cardW: (width - 3 * spacing) / 4

        StatCard {
            width: row1.cardW; height: row1.height
            title: "PROCESSOR"
            lore: "Strength"
            big: Math.round(page.cpu * 100) + "%"
            detail: "\u{f0ee0} " + page.threads + " threads"
            value: page.cpu
            history: page.cpuHist
        }
        StatCard {
            width: row1.cardW; height: row1.height
            title: "MEMORY"
            lore: "Mind"
            big: Math.round(page.memUsed / page.memTotal * 100) + "%"
            detail: page.gib(page.memUsed) + " / " + page.gib(page.memTotal) + " GiB"
            value: page.memUsed / page.memTotal
            history: page.memHist
        }
        StatCard {
            width: row1.cardW; height: row1.height
            title: "HEAT"
            lore: "Fire"
            big: page.tempPath === "" ? "–" : Math.round(page.temp) + "°C"
            detail: "CPU package"
            value: Math.min(1, page.temp / 100)
            warnAt: 0.85
            history: page.tempHist
        }
        StatCard {
            width: row1.cardW; height: row1.height
            title: "STORAGE"
            lore: "Endurance"
            big: Math.round(page.diskUsed / page.diskSize * 100) + "%"
            detail: (page.diskUsed / 1e9).toFixed(0) + " / " + (page.diskSize / 1e9).toFixed(0) + " GB  ·  /"
            value: page.diskUsed / page.diskSize
        }
    }

    // ---- Row 2: battery (the golden flask) and power profile ----------------------------
    Card {
        id: battery
        anchors.top: row1.bottom
        anchors.topMargin: page.gap
        anchors.bottom: parent.bottom
        width: (parent.width - page.gap) / 2
        title: "SACRED FLASK"
        lore: "Vigour"

        readonly property var dev: UPower.displayDevice
        readonly property real pct: dev && dev.ready ? dev.percentage : 0
        readonly property bool charging: dev && dev.state === UPowerDeviceState.Charging
        readonly property bool full: dev && (dev.state === UPowerDeviceState.FullyCharged || dev.state === UPowerDeviceState.PendingCharge)
        function hm(s) {
            const h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60);
            return h > 0 ? h + " h " + m + " min" : m + " min";
        }

        Row {
            id: flaskRow
            spacing: 18
            Image {
                anchors.verticalCenter: parent.verticalCenter
                width: 64; height: 64
                source: "file://" + Quickshell.env("HOME") + "/.local/share/elden-rice/flask/flask-"
                        + Math.min(100, Math.max(0, Math.round(battery.pct * 10) * 10)) + ".png"
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Text {
                    text: Math.round(battery.pct * 100) + "%"
                    color: battery.pct <= 0.15 && !battery.charging ? Theme.red_hi : Theme.primary_hi
                    font.family: Theme.serif
                    font.pixelSize: 30
                    font.weight: Font.Bold
                }
                Text {
                    text: battery.charging ? "\u{f0084}  Charging · full in " + battery.hm(battery.dev.timeToFull)
                        : battery.full ? "\u{f06a5}  Plugged in"
                        : battery.dev && battery.dev.timeToEmpty > 0 ? "\u{f008e}  " + battery.hm(battery.dev.timeToEmpty) + " left"
                        : "\u{f008e}  On battery"
                    color: Theme.fg
                    font.family: Theme.mono
                    font.pixelSize: 13
                }
                Text {
                    // battery wear: how much it holds now vs. when new (laptops report it)
                    visible: battery.dev && battery.dev.healthPercentage > 0
                    text: "Health " + Math.round(battery.dev ? battery.dev.healthPercentage : 0) + "%"
                    color: Theme.fg_dim
                    font.family: Theme.mono
                    font.pixelSize: 11
                }
            }
        }
        // item description, in the game's style
        Divider {
            id: flaskRule
            anchors.top: flaskRow.bottom
            anchors.topMargin: 6
            width: parent.width
            knotWidth: 50
        }
        Text {
            anchors.top: flaskRule.bottom
            anchors.topMargin: 4
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: battery.charging ? "The flask is refilling at a site of grace."
                : battery.full ? "Filled to the brim. No need to rest."
                : battery.pct <= 0.15 ? "Nearly drained. Seek a site of grace, Tarnished."
                : "A golden vessel of restoring tears. Drink sparingly."
            color: Theme.fg_dim
            font.family: Theme.serif
            font.pixelSize: 11
            font.italic: true
        }
    }

    Card {
        id: profiles
        anchors.top: row1.bottom
        anchors.topMargin: page.gap
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: (parent.width - page.gap) / 2
        title: "POWER PROFILE"
        lore: "Stance"

        // power-profiles-daemon must be running (systemctl status power-profiles-daemon)
        Row {
            id: profileRow
            width: parent.width
            height: parent.height - 24
            spacing: 8
            Repeater {
                model: [
                    { p: PowerProfile.PowerSaver,  icon: "\u{f032a}", name: "Saver" },
                    { p: PowerProfile.Balanced,    icon: "\u{f05d1}", name: "Balanced" },
                    { p: PowerProfile.Performance, icon: "\u{f04c5}", name: "Performance" }
                ]
                Rectangle {
                    id: btn
                    required property var modelData
                    readonly property bool active: PowerProfiles.profile === modelData.p
                    readonly property bool available: modelData.p !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile
                    width: (parent.width - 16) / 3
                    height: parent.height
                    opacity: available ? 1 : 0.35
                    color: active ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.18)
                         : hover.containsMouse ? Theme.surface_hi : "transparent"
                    border.color: active ? Theme.primary : Theme.border
                    border.width: 1

                    Rectangle {   // diamond on the top edge of the active one
                        visible: btn.active
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: -width / 2
                        width: 9; height: 9
                        rotation: 45
                        color: Theme.primary_hi
                        border.color: Theme.primary_dark
                        border.width: 1
                    }
                    Rectangle {   // gold line under the active one, like the tabs
                        visible: btn.active
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width * 0.6; height: 2
                        color: Theme.primary
                    }
                    Column {
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: btn.modelData.icon
                            color: btn.active ? Theme.primary_hi : Theme.fg_dim
                            font.family: Theme.mono
                            font.pixelSize: 28
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: btn.modelData.name
                            color: btn.active ? Theme.primary_hi : Theme.fg
                            font.family: Theme.serif
                            font.pixelSize: 13
                            font.weight: Font.Bold
                        }
                    }
                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: btn.available
                        cursorShape: Qt.PointingHandCursor
                        onClicked: PowerProfiles.profile = btn.modelData.p
                    }
                }
            }
        }
        // what the chosen stance does, in the game's style
        Text {
            anchors.bottom: parent.bottom
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: PowerProfiles.profile === PowerProfile.PowerSaver ? "Tread softly. Conserve what light remains."
                : PowerProfiles.profile === PowerProfile.Performance ? "Burn bright, as the Erdtree once did."
                : "Neither haste nor rest: the way of the Tarnished."
            color: Theme.fg_dim
            font.family: Theme.serif
            font.pixelSize: 11
            font.italic: true
        }
    }
}
