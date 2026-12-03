// YouDied — the idle screen. After a while without input, hypridle calls
//   qs ipc call youdied die      -> the screen fades to black and "YOU DIED" slowly appears
//   qs ipc call youdied revive   -> (any mouse/key input) it fades away again
// The picture is ~/.local/share/elden-rice/you-died.png (the user's own screenshot,
// kept outside the repo like the other game art).
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    property bool dead: false

    // stay mapped while fading out, then unmap
    visible: dead || black.opacity > 0
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore            // cover the bar too
    WlrLayershell.namespace: "elden-youdied"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None   // don't steal keys

    Rectangle {
        id: black
        anchors.fill: parent
        color: "black"
        opacity: win.dead ? 1 : 0
        Behavior on opacity {
            NumberAnimation { duration: win.dead ? 2500 : 600; easing.type: Easing.InOutQuad }
        }
    }

    Image {
        id: text
        anchors.centerIn: parent
        source: "file://" + Quickshell.env("HOME") + "/.local/share/elden-rice/you-died.png"
        // the picture is small: draw it about half the screen wide, smoothed
        width: parent.width * 0.42
        height: width * sourceSize.height / Math.max(1, sourceSize.width)
        smooth: true
        mipmap: true
        fillMode: Image.PreserveAspectFit

        // like the game: the words fade in after the screen goes dark, and keep growing slowly
        opacity: 0
        scale: 0.92
        states: State {
            name: "dead"; when: win.dead
            PropertyChanges { target: text; opacity: 1; scale: 1.04 }
        }
        transitions: [
            Transition {
                to: "dead"
                SequentialAnimation {
                    PauseAnimation { duration: 1200 }
                    ParallelAnimation {
                        NumberAnimation { property: "opacity"; duration: 2500; easing.type: Easing.InQuad }
                        NumberAnimation { property: "scale"; duration: 9000; easing.type: Easing.OutCubic }
                    }
                }
            },
            Transition {
                from: "dead"
                NumberAnimation { properties: "opacity,scale"; duration: 400 }
            }
        ]
    }
}
