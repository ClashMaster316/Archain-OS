import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import ".."

// Keybind cheat sheet:  qs ipc call keys toggle
// Type to search, Esc to close. When you change a bind in hyprland.lua, change it here too.
Scope {
    id: root

    property bool open: false
    property string query: ""

    // ── Your shortcuts: [keys, what it does] ─────────────────────────
    readonly property var columns: [
        [
            { "name": "Apps", "binds": [
                ["Super T", "Terminal"],
                ["Super E", "File manager"],
                ["Super W", "Browser"],
                ["Super C", "Editor"],
                ["Super G", "Gamemode"],
                ["Super Space", "App launcher"] ] },
            { "name": "Shell", "binds": [
                ["Super /", "This cheat sheet"],
                ["Super Tab", "Workspace overview"],
                ["Super B", "Wallpaper carousel"],
                ["Super X", "Power menu"],
                ["Super L", "Lock screen"],
                ["Super .", "Emoji search"],
                ["Super V", "Clipboard history"],
                ["Super A", "Open windows"] ] }
        ],
        [
            { "name": "Windows", "binds": [
                ["Alt Tab", "Switch window"],
                ["Super F", "Fullscreen"],
                ["Super Shift F", "Maximize"],
                ["Super Q", "Close window"],
                ["Super Alt Space", "Toggle floating"],
                ["Super Alt C", "Center window"],
                ["Super U", "Pseudo-tile"],
                ["Super J", "Toggle split"],
                ["Super Arrows", "Move focus"],
                ["Super Left drag", "Move window"],
                ["Super Right drag", "Resize window"] ] },
            { "name": "Session", "binds": [
                ["Super M", "Log out of Hyprland"],
                ["Ctrl Shift S", "Screenshot a region"] ] }
        ],
        [
            { "name": "Workspaces", "binds": [
                ["Super 1-0", "Go to workspace"],
                ["Super Shift 1-0", "Send window there"],
                ["Super S", "Scratchpad"],
                ["Super Shift S", "Send to scratchpad"],
                ["Super Scroll", "Next / previous"],
                ["3-finger swipe", "Switch workspace"] ] },
            { "name": "Media", "binds": [
                ["Volume keys", "Volume and mute"],
                ["Brightness keys", "Screen brightness"],
                ["Play / Next / Prev", "Control music"] ] }
        ]
    ]

    function matches(bind) {
        const q = query.trim().toLowerCase();
        return q === "" || (bind[0] + " " + bind[1]).toLowerCase().indexOf(q) >= 0;
    }

    function toggle() {
        if (open) {
            open = false;
            return;
        }
        const mon = Hyprland.focusedMonitor;
        const screen = Quickshell.screens.find(s => mon && s.name === mon.name);
        if (screen)
            win.screen = screen;
        input.text = "";
        open = true;
        input.forceActiveFocus();
    }

    IpcHandler {
        target: "keys"

        function toggle(): void {
            root.toggle();
        }
    }

    PanelWindow {
        id: win

        visible: root.open || backdrop.opacity > 0.001
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "cheatsheet"
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        BackgroundEffect.blurRegion: Region {
            item: backdrop
        }

        Rectangle {
            id: backdrop

            anchors.fill: parent
            color: "#80000000"
            opacity: root.open ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.toggle()
            }

            Rectangle {
                id: panel

                anchors.centerIn: parent
                anchors.verticalCenterOffset: root.open ? 0 : 30
                width: 1000
                height: 560
                // shrink to fit on small screens
                scale: Math.min(1, (backdrop.width - 40) / width, (backdrop.height - 40) / height)
                radius: 28
                color: Theme.glass
                border.width: 1
                border.color: "#30ffffff"

                Behavior on anchors.verticalCenterOffset {
                    NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
                }

                // swallow clicks so they don't close the sheet
                MouseArea {
                    anchors.fill: parent
                }

                Text {
                    x: 28
                    y: 24
                    text: "Keybinds"
                    color: "#ffffff"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 20
                    font.weight: Font.Bold
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 28
                    y: 18
                    width: 260
                    height: 36
                    radius: 18
                    color: Theme.glassDark
                    border.width: 1
                    border.color: Theme.accent60

                    TextInput {
                        id: input

                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        color: "#ffffff"
                        font.family: "JetBrains Mono"
                        font.pixelSize: 13
                        onTextChanged: root.query = text
                        Keys.onEscapePressed: root.toggle()
                    }

                    Text {
                        x: 16
                        anchors.verticalCenter: parent.verticalCenter
                        visible: input.text === ""
                        text: "Type to search"
                        color: "#777777"
                        font.family: "JetBrains Mono"
                        font.pixelSize: 13
                    }
                }

                Row {
                    x: 28
                    y: 76
                    spacing: 28

                    Repeater {
                        model: root.columns

                        delegate: Column {
                            required property var modelData

                            width: 296
                            spacing: 18

                            Repeater {
                                model: parent.modelData

                                delegate: Column {
                                    id: group

                                    required property var modelData

                                    width: parent.width
                                    spacing: 6

                                    Text {
                                        text: group.modelData.name
                                        color: Theme.accent
                                        font.family: "JetBrains Mono"
                                        font.pixelSize: 13
                                        font.weight: Font.Bold
                                    }

                                    Repeater {
                                        model: group.modelData.binds

                                        delegate: Item {
                                            id: line

                                            required property var modelData

                                            width: group.width
                                            height: 24
                                            // search dims the others, so nothing jumps around
                                            opacity: root.matches(modelData) ? 1 : 0.15

                                            Behavior on opacity { NumberAnimation { duration: 140 } }

                                            Text {
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: line.modelData[1]
                                                color: "#dddddd"
                                                font.family: "JetBrains Mono"
                                                font.pixelSize: 11
                                            }

                                            Rectangle {
                                                anchors.right: parent.right
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: keysText.implicitWidth + 14
                                                height: 20
                                                radius: 6
                                                color: Theme.glassDark
                                                border.width: 1
                                                border.color: "#30ffffff"

                                                Text {
                                                    id: keysText
                                                    anchors.centerIn: parent
                                                    text: line.modelData[0]
                                                    color: "#ffffff"
                                                    font.family: "JetBrains Mono"
                                                    font.pixelSize: 10
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
