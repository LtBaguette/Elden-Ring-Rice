// Elden Ring login screen for SDDM — "Great Rune", a copy of the hyprlock lock screen.
//
// SDDM runs as its own user and can't read /home, so everything this file uses
// (font, rune, blurred wallpaper, colours in theme.conf) is copied next to it by
// sddm/install.sh. Don't point it at files in the home folder.
//
// What SDDM gives this file:
//   sddm         login(user, password, sessionIndex), powerOff(), reboot(), loginFailed signal
//   userModel    the users (lastUser = who logged in last)
//   sessionModel the sessions in /usr/share/wayland-sessions (lastIndex = last used)
//   config       the values in theme.conf
//   keyboard     capsLock state

import QtQuick
import QtQuick.Effects

Item {
    id: root
    width: 1920
    height: 1200

    // ---- colours (theme.conf, written by install.sh from the active rice theme) ----
    readonly property color bg:         config.bg
    readonly property color fg:         config.fg
    readonly property color fgDim:      config.fg_dim
    readonly property color primary:    config.primary
    readonly property color primaryHi:  config.primary_hi
    readonly property color redHi:      config.red_hi
    readonly property color glow:       config.glow

    FontLoader { id: cinzel; source: "Cinzel.ttf" }
    readonly property string serif: cinzel.status === FontLoader.Ready ? cinzel.font.family : "serif"

    // ---- who logs in, and into which session ----
    // Last user if SDDM remembers one, otherwise the first user on the system.
    property string firstUser: ""
    Repeater {
        model: userModel
        delegate: Item { Component.onCompleted: if (index === 0) root.firstUser = model.name }
    }
    readonly property string user: userModel.lastUser !== "" ? userModel.lastUser : firstUser
    property int session: sessionModel.lastIndex

    property bool failed: false

    Connections {
        target: sddm
        function onLoginFailed() {
            root.failed = true
            password.text = ""
            password.forceActiveFocus()
        }
    }

    // ---- background: the wallpaper, already blurred + darkened by install.sh ----
    Rectangle { anchors.fill: parent; color: root.bg }
    Image {
        anchors.fill: parent
        source: "background.jpg"
        fillMode: Image.PreserveAspectCrop
    }

    // ---- the Great Rune, glowing in the theme colour ----
    Image {
        id: rune
        source: "rune.png"
        width: 150; height: 150
        fillMode: Image.PreserveAspectFit
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -130
        layer.enabled: true
        layer.effect: MultiEffect {          // "shadow" with no offset = a glow around the rune
            shadowEnabled: true
            shadowColor: root.glow
            shadowBlur: 1.0
            shadowScale: 1.0
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 0
            blurMax: 64
        }
    }

    // ---- clock and date ----
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Text {
        id: clock
        text: Qt.formatTime(root.now, "HH:mm")
        color: root.fg
        font.family: root.serif
        font.pixelSize: 72
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 5
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "#cc000000"
            shadowBlur: 0.5
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 0
        }
    }

    Text {
        text: Qt.formatDate(root.now, "dddd · d MMMM").toUpperCase()
        color: root.fgDim
        font.family: root.serif
        font.pixelSize: 17
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 60
    }

    // ---- password: plain text over a thin line with a diamond in the middle ----
    TextInput {
        id: password
        width: 300; height: 40
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 125
        horizontalAlignment: TextInput.AlignHCenter
        verticalAlignment: TextInput.AlignVCenter
        echoMode: TextInput.Password
        passwordCharacter: "•"
        color: root.fg
        font.family: root.serif
        font.pixelSize: 18
        font.letterSpacing: 4
        cursorVisible: false
        cursorDelegate: Item {}
        clip: true
        focus: true
        Component.onCompleted: forceActiveFocus()

        onTextEdited: root.failed = false
        // Empty Enter does nothing (same as hyprlock's ignore_empty_input)
        onAccepted: if (text !== "") sddm.login(root.user, text, root.session)
        Keys.onEscapePressed: text = ""
    }

    // placeholder / messages, shown while the field is empty
    Text {
        anchors.centerIn: password
        visible: password.text === ""
        text: root.failed ? "The word is wrong"
            : keyboard.capsLock ? "Caps Lock is on"
            : "You, I'm afraid, are maidenless"
        color: root.failed ? root.redHi : keyboard.capsLock ? root.primaryHi : root.fgDim
        font.family: root.serif
        font.pixelSize: 15
        font.italic: true
    }

    // the underline
    Rectangle {
        id: line
        width: 300; height: 1
        color: root.failed ? root.redHi : root.primary
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 147
    }

    // the small diamond on the line (a square turned 45 degrees)
    Rectangle {
        width: 7; height: 7
        rotation: 45
        color: root.failed ? root.redHi : root.primaryHi
        anchors.centerIn: line
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: root.glow
            shadowBlur: 0.6
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 0
        }
    }

    // ---- bottom corners: session (left), power (right). Small and dim, like the rest. ----
    component Corner: Text {
        property bool hovered: area.containsMouse
        signal clicked()
        color: hovered ? root.primaryHi : root.fgDim
        font.family: root.serif
        font.pixelSize: 13
        font.letterSpacing: 2
        MouseArea {
            id: area
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    // Click to cycle through the sessions (Hyprland / Hyprland uwsm-managed / ...)
    Corner {
        id: sessionName
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 28
        text: "◆  " + sessionNames.nameAt(root.session).toUpperCase()
        visible: sessionModel.rowCount() > 1
        onClicked: {
            root.session = (root.session + 1) % sessionModel.rowCount()
            password.forceActiveFocus()
        }
    }
    // sessionModel has no simple "name of row N", so collect the names once.
    Repeater {
        id: sessionNames
        model: sessionModel
        property var names: []
        function nameAt(i) { return i >= 0 && i < names.length ? names[i] : "" }
        delegate: Item {
            Component.onCompleted: {
                const n = sessionNames.names.slice()
                n[index] = model.name
                sessionNames.names = n
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 28
        spacing: 26
        Corner { text: "RESTART"; onClicked: sddm.reboot() }
        Corner { text: "SHUT DOWN"; onClicked: sddm.powerOff() }
    }
}
