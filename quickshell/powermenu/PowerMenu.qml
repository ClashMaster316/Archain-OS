import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import ".."

// Full-screen power menu:  qs ipc call power toggle
// Arrows / Tab to move, Enter to choose, Esc to close. L, E, S, R and P also work.
Scope {
    id: root

    signal opening()
    signal lockRequested()

    property bool open: false
    property int current: 0
    property int armed: -1      // button waiting for a second press

    readonly property var actions: [
        { "name": "Lock",      "icon": "\uf023", "key": "L", "confirm": false, "cmd": [] },
        { "name": "Log out",   "icon": "\uf2f5", "key": "E", "confirm": true,  "cmd": ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { "name": "Suspend",   "icon": "\uf186", "key": "S", "confirm": false, "cmd": ["systemctl", "suspend"] },
        { "name": "Reboot",    "icon": "\uf021", "key": "R", "confirm": true,  "cmd": ["systemctl", "reboot"] },
        { "name": "Power off", "icon": "\uf011", "key": "P", "confirm": true,  "cmd": ["systemctl", "poweroff"] }
    ]

    function show() {
        if (open)
            return;
        opening();
        const mon = Hyprland.focusedMonitor;
        const screen = Quickshell.screens.find(s => mon && s.name === mon.name);
        if (screen)
            win.screen = screen;
        current = 0;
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

        visible: root.open || backdrop.opacity > 0.001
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

        // blur the whole screen while the menu is up
        BackgroundEffect.blurRegion: Region {
            item: backdrop
        }

        Rectangle {
            id: backdrop

            anchors.fill: parent
            color: "#80000000"
            opacity: root.open ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.hide()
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
                    } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) {
                        root.select(root.current - 1);
                    } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) {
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

            Row {
                anchors.centerIn: parent
                spacing: 18
                scale: root.open ? 1 : 0.9

                Behavior on scale {
                    NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
                }

                Repeater {
                    model: root.actions

                    delegate: Rectangle {
                        id: button

                        required property var modelData
                        required property int index
                        readonly property bool selected: root.current === index

                        width: 130
                        height: 130
                        radius: 28
                        color: Theme.glass
                        border.width: selected ? 2 : 1
                        border.color: selected ? Theme.accent : "#30ffffff"

                        TextMetrics {
                            id: ink
                            font: glyph.font
                            text: glyph.text
                        }

                        Text {
                            id: glyph
                            // center the drawn glyph, not the space the font reserves for it
                            x: button.width / 2 - (ink.tightBoundingRect.x + ink.tightBoundingRect.width / 2)
                            y: 32
                            text: button.modelData.icon
                            color: button.selected ? Theme.accent : "#ffffff"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 34
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 92
                            text: root.armed === button.index ? "Confirm?" : button.modelData.name
                            color: root.armed === button.index ? Theme.accent : "#ffffff"
                            font.family: "JetBrains Mono"
                            font.pixelSize: 13
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onPositionChanged: {
                                if (root.current !== button.index)
                                    root.select(button.index);
                            }
                            onClicked: root.activate(button.index)
                        }
                    }
                }
            }
        }
    }
}
