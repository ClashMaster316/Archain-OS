import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import ".."

// Power menu on the left edge:  qs ipc call power toggle
// Up / Down / Tab to move, Enter to choose, Esc to close. L, E, S, R and P also work.
Scope {
    id: root

    signal opening()
    signal lockRequested()

    property bool open: false
    property int current: 0
    property int armed: -1      // button waiting for a second press

    readonly property var actions: [
        { "name": "Suspend",   "icon": "\uf186", "key": "S", "confirm": false, "cmd": ["systemctl", "suspend"] },
        { "name": "Log out",   "icon": "\uf2f5", "key": "E", "confirm": true,  "cmd": ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { "name": "Power off", "icon": "\uf011", "key": "P", "confirm": true,  "cmd": ["systemctl", "poweroff"] },
        { "name": "Restart",   "icon": "\uf021", "key": "R", "confirm": true,  "cmd": ["systemctl", "reboot"] },
        { "name": "Lock",      "icon": "\uf023", "key": "L", "confirm": false, "cmd": [] }
    ]

    function show() {
        if (open)
            return;
        opening();
        const mon = Hyprland.focusedMonitor;
        const screen = Quickshell.screens.find(s => mon && s.name === mon.name);
        if (screen)
            win.screen = screen;
        current = 2;           // the middle button
        armed = -1;
        open = true;
        keys.forceActiveFocus();
    }

    function hide() {
        open = false;
        armed = -1;
    }

    function select(i) {
        current = (i + actions.length) % actions.length;
        armed = -1;
    }

    function activate(i) {
        const a = actions[i];
        current = i;
        if (a.confirm && armed !== i) {
            armed = i;
            return;
        }
        hide();
        if (a.cmd.length === 0)
            lockRequested();
        else
            Quickshell.execDetached(a.cmd);
    }

    IpcHandler {
        target: "power"

        function toggle(): void {
            if (root.open)
                root.hide();
            else
                root.show();
        }
    }

    PanelWindow {
        id: win

        visible: root.open || progress > 0.001
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "power-menu"
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        // blur only behind the five buttons
        // Drop the blur while the buttons are almost off screen: with a region entirely
        // outside the window, Hyprland can blur the whole screen for a frame
        BackgroundEffect.blurRegion: progress > 0.4 ? blurShape : null

        Region {
            id: blurShape

            Region {
                readonly property var b: buttons.count > 0 ? buttons.itemAt(0) : null
                x: b ? Math.round(b.bx) : 0
                y: b ? Math.round(b.by) : 0
                width: b ? Math.round(b.size) : 0
                height: b ? Math.round(b.size) : 0
                radius: b ? Math.round(b.br) : 0
            }
            Region {
                readonly property var b: buttons.count > 1 ? buttons.itemAt(1) : null
                x: b ? Math.round(b.bx) : 0
                y: b ? Math.round(b.by) : 0
                width: b ? Math.round(b.size) : 0
                height: b ? Math.round(b.size) : 0
                radius: b ? Math.round(b.br) : 0
            }
            Region {
                readonly property var b: buttons.count > 2 ? buttons.itemAt(2) : null
                x: b ? Math.round(b.bx) : 0
                y: b ? Math.round(b.by) : 0
                width: b ? Math.round(b.size) : 0
                height: b ? Math.round(b.size) : 0
                radius: b ? Math.round(b.br) : 0
            }
            Region {
                readonly property var b: buttons.count > 3 ? buttons.itemAt(3) : null
                x: b ? Math.round(b.bx) : 0
                y: b ? Math.round(b.by) : 0
                width: b ? Math.round(b.size) : 0
                height: b ? Math.round(b.size) : 0
                radius: b ? Math.round(b.br) : 0
            }
            Region {
                readonly property var b: buttons.count > 4 ? buttons.itemAt(4) : null
                x: b ? Math.round(b.bx) : 0
                y: b ? Math.round(b.by) : 0
                width: b ? Math.round(b.size) : 0
                height: b ? Math.round(b.size) : 0
                radius: b ? Math.round(b.br) : 0
            }
        }

        // 0 = tucked away off the left edge, 1 = fully out
        property real progress: root.open ? 1 : 0

        Behavior on progress {
            NumberAnimation {
                duration: root.open ? 300 : 200
                // ease out on the way in, speed up on the way out so it doesn't crawl at the end
                easing.type: root.open ? Easing.OutCubic : Easing.InCubic
            }
        }

        // clicking anywhere else closes the menu
        MouseArea {
            property real scrolled: 0      // one mouse notch = 120

            anchors.fill: parent
            onClicked: root.hide()
            onWheel: wheel => {
                scrolled += wheel.angleDelta.y;
                const steps = Math.trunc(scrolled / 120);
                if (steps === 0)
                    return;
                scrolled -= steps * 120;
                // scroll down moves down; stops at the ends
                const next = Math.max(0, Math.min(root.actions.length - 1, root.current - steps));
                if (next !== root.current)
                    root.select(next);
            }
        }

        Item {
            id: keys

            focus: true

            Keys.onPressed: event => {
                event.accepted = true;
                if (event.isAutoRepeat)
                    return;
                if (event.key === Qt.Key_Escape) {
                    root.hide();
                } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab) {
                    root.select(root.current - 1);
                } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab) {
                    root.select(root.current + 1);
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    root.activate(root.current);
                } else {
                    const i = root.actions.findIndex(a => a.key === event.text.toUpperCase());
                    if (i >= 0)
                        root.activate(i);
                }
            }
        }

        Repeater {
            id: buttons

            model: root.actions

            // Each button has a fixed slot, so growing one never pushes the others around
            delegate: Item {
                id: slot

                required property var modelData
                required property int index
                readonly property int distance: Math.abs(index - root.current)
                readonly property bool selected: distance === 0

                // selected is biggest and furthest out, its neighbours in between
                property real size: selected ? 96 : distance === 1 ? 80 : 66
                property real reach: selected ? 52 : distance === 1 ? 32 : 14

                Behavior on size {
                    NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 1.4 }
                }
                Behavior on reach {
                    NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 1.4 }
                }

                // where the button is on screen (used for the blur too)
                readonly property real bx: reach * win.progress - (size + 8) * (1 - win.progress)
                readonly property real by: y + (height - size) / 2
                readonly property real br: size * 0.32

                y: (win.height - root.actions.length * height) / 2 + index * height
                width: 170
                height: 100

                Rectangle {
                    id: button

                    x: slot.bx
                    y: (slot.height - slot.size) / 2
                    width: slot.size
                    height: slot.size
                    radius: slot.br
                    color: Theme.glass
                    border.width: slot.selected ? 2 : 1
                    border.color: slot.selected ? Theme.accent : "#30ffffff"

                    TextMetrics {
                        id: ink
                        font: glyph.font
                        text: glyph.text
                    }

                    Text {
                        id: glyph
                        // center the drawn glyph, not the space the font reserves for it
                        x: button.width / 2 - (ink.tightBoundingRect.x + ink.tightBoundingRect.width / 2)
                        anchors.verticalCenter: parent.verticalCenter
                        text: slot.modelData.icon
                        color: slot.selected ? Theme.accent : "#ffffff"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: Math.round(slot.size * 0.32)
                    }
                }

                // name of the selected button
                Rectangle {
                    x: button.x + button.width + 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: label.implicitWidth + 24
                    height: 30
                    radius: 15
                    color: "#e00e0e0e"   // not blurred, so more solid to stay readable
                    opacity: slot.selected ? win.progress : 0
                    visible: opacity > 0

                    Behavior on opacity {
                        enabled: root.open      // when closing, just follow the buttons
                        NumberAnimation { duration: 160 }
                    }

                    Text {
                        id: label
                        anchors.centerIn: parent
                        text: root.armed === slot.index ? "Confirm?" : slot.modelData.name
                        color: root.armed === slot.index ? Theme.accent : "#ffffff"
                        font.family: "JetBrains Mono"
                        font.pixelSize: 13
                    }
                }

                MouseArea {
                    width: parent.width
                    height: parent.height
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: {
                        if (root.current !== slot.index)
                            root.select(slot.index);
                    }
                    onClicked: root.activate(slot.index)
                }
            }
        }
    }
}
