// Weather — from wttr.in (JSON), refreshed every 30 minutes; after a failed fetch (e.g. at login,
// before Wi-Fi is up) it retries every minute until one works.
// Location: wttr.in guesses it from your internet connection (a VPN can fool it).
import QtQuick
import Quickshell.Io
import qs

Card {
    id: card
    title: "SKIES"
    lore: place
    property string temp: "–"
    property string desc: "Loading…"
    property string place: ""
    property int code: 0
    property bool night: false
    property bool ok: false        // last fetch worked -> slow refresh; failed -> retry soon

    // wttr.in weather codes -> Nerd Font weather icons
    function icon(c, isNight) {
        if (c === 113) return isNight ? "󰖔" : "󰖙";                       // clear
        if (c === 116) return isNight ? "󰼱" : "󰖕";                       // partly cloudy
        if ([119, 122].includes(c)) return "󰖐";                            // cloudy
        if ([143, 248, 260].includes(c)) return "󰖑";                       // fog
        if ([200, 386, 389, 392, 395].includes(c)) return "󰖓";             // thunder
        if ([179, 227, 230, 323, 326, 329, 332, 335, 338, 368, 371].includes(c)) return "󰖘"; // snow
        if ([182, 185, 281, 284, 311, 314, 317, 350, 362, 365, 374, 377].includes(c)) return "󰙿"; // sleet
        if ([299, 302, 305, 308, 356, 359].includes(c)) return "󰖖";         // rain
        if (c >= 176) return "󰖗";                                          // light rain/drizzle
        return "󰖐";
    }

    Row {
        anchors.centerIn: parent
        spacing: 16
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: card.icon(card.code, card.night)
            color: Theme.primary
            font.family: Theme.mono
            font.pixelSize: 46
            style: Text.Raised; styleColor: "black"
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Text {
                text: card.temp + "°C"
                color: Theme.primary_hi
                font.family: Theme.serif
                font.pixelSize: 26
                font.weight: Font.Bold
                style: Text.Raised; styleColor: "black"
            }
            Text {
                text: card.desc
                color: Theme.fg
                font.family: Theme.mono
                font.pixelSize: 13
            }
        }
    }

    Process {
        id: fetch
        command: ["curl", "-sf", "--max-time", "10", "https://wttr.in/?format=j1"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const j = JSON.parse(text);
                    const cur = j.current_condition[0];
                    card.temp = cur.temp_C;
                    card.desc = cur.weatherDesc[0].value;
                    card.code = parseInt(cur.weatherCode);
                    card.place = j.nearest_area[0].areaName[0].value;
                    const h = new Date().getHours();
                    card.night = h < 6 || h >= 20;
                    card.ok = true;
                } catch (e) {
                    card.ok = false;
                    // keep the last good reading if there is one; only say so if there never was
                    if (card.temp === "–") card.desc = "Weather unavailable";
                }
            }
        }
    }
    Timer {
        interval: card.ok ? 30 * 60 * 1000 : 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: fetch.running = true
    }
}
