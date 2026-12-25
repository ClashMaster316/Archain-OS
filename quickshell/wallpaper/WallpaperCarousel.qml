import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import ".."

// Wallpaper carousel along the bottom:  qs ipc call wallpaper toggle
// Scroll or Left / Right to browse, Enter or click the big one to apply, R for random, Esc to close.
Scope {
    id: root

    property bool open: false
    property int current: 0
    // where the carousel is right now; glides after "current" and every card is drawn from it
    property real position: current
    property bool glide: true

    Behavior on position {
        enabled: root.glide
        // keeps its speed when you scroll again mid-way, instead of stopping and restarting
        SmoothedAnimation { velocity: -1; duration: 300 }
    }

    // value at distance 0, 1 and 2+ from the middle, blended in between
    function blend(d, middle, next, far) {
        return d < 1 ? middle + (next - middle) * d : d < 2 ? next + (far - next) * (d - 1) : far;
    }
    property string applied: ""     // path of the wallpaper in use

    readonly property string home: Quickshell.env("HOME")
    readonly property string script: home + "/.config/quickshell/scripts/set-wallpaper.sh"
    readonly property int count: folder.count

    function toggle() {
        if (open) {
            open = false;
            return;
        }
        const mon = Hyprland.focusedMonitor;
        const screen = Quickshell.screens.find(s => mon && s.name === mon.name);
        if (screen)
            win.screen = screen;
        open = true;
        currentRead.running = true;
        keys.forceActiveFocus();
    }

    function step(by) {
        current = Math.max(0, Math.min(count - 1, current + by));
    }

    function apply(i) {
        if (i < 0 || i >= count)
            return;
        current = i;
        applied = folder.get(i, "filePath");
        Quickshell.execDetached(["sh", script, applied]);
    }

    IpcHandler {
        target: "wallpaper"

        function toggle(): void {
            root.toggle();
        }
    }

    FolderListModel {
        id: folder
        folder: "file://" + encodeURI(root.home + "/Pictures/Wallpapers")
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.gif"]
        caseSensitive: false
        showDirs: false
        sortField: FolderListModel.Name
    }

    // start on the wallpaper that is in use
    Process {
        id: currentRead
        command: ["sh", root.script, "--current"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.applied = this.text.trim();
                root.glide = false;      // jump there, no scrolling past everything
                for (let i = 0; i < root.count; i++) {
                    if (folder.get(i, "filePath") === root.applied)
                        root.current = i;
                }
                root.glide = true;
            }
        }
    }

    PanelWindow {
        id: win

        // 0 = below the screen, 1 = in place
        property real progress: root.open ? 1 : 0

        Behavior on progress {
            NumberAnimation {
                duration: root.open ? 420 : 240
                easing.type: root.open ? Easing.OutCubic : Easing.InCubic
            }
        }

        visible: root.open || progress > 0.001
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "wallpaper-carousel"
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        Item {
            id: stage
            anchors.fill: parent

            // clicking above the carousel closes it; scrolling anywhere browses
            MouseArea {
                property real scrolled: 0

                anchors.fill: parent
                onClicked: root.toggle()
                onWheel: wheel => {
                    scrolled += wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
                    const steps = Math.trunc(scrolled / 120);
                    if (steps === 0)
                        return;
                    scrolled -= steps * 120;
                    root.step(-steps);
                }
            }

            Item {
                id: keys
                focus: true

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape)
                        root.toggle();
                    else if (event.key === Qt.Key_Left)
                        root.step(-1);
                    else if (event.key === Qt.Key_Right)
                        root.step(1);
                    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                        root.apply(root.current);
                    else if (event.key === Qt.Key_R && root.count > 1)
                        root.apply((root.current + 1 + Math.floor(Math.random() * (root.count - 1))) % root.count);
                    else
                        return;
                    event.accepted = true;
                }
            }

            Item {
                id: tray

                width: parent.width
                height: 340
                y: parent.height - height * win.progress

                // shade so the thumbnails stand out on bright wallpapers
                Rectangle {
                    anchors.fill: parent
                    opacity: win.progress
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#00000000" }
                        GradientStop { position: 1.0; color: "#d9000000" }
                    }
                }

                // theme colors
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 8
                    spacing: 12

                    Repeater {
                        model: Theme.themes

                        delegate: Rectangle {
                            required property var modelData

                            width: 22
                            height: 22
                            radius: 11
                            color: modelData.color
                            border.width: Theme.current === modelData.name ? 3 : 1
                            border.color: Theme.current === modelData.name ? "#ffffff" : "#40ffffff"
                            scale: themeMouse.containsMouse ? 1.2 : 1

                            Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }

                            MouseArea {
                                id: themeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Theme.set(parent.modelData.name)
                            }
                        }
                    }
                }

                // name of the selected image
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 44
                    text: root.count > 0 ? folder.get(root.current, "fileBaseName") : "No images in ~/Pictures/Wallpapers"
                    textFormat: Text.PlainText
                    color: "#ffffff"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Repeater {
                    model: folder

                    delegate: Item {
                        id: card

                        required property int index
                        required property string filePath
                        required property url fileUrl

                        readonly property bool selected: index === root.current
                        readonly property real offset: index - root.position
                        readonly property real distance: Math.abs(offset)

                        // selected is biggest and highest, its neighbours in between
                        width: root.blend(distance, 340, 240, 180)
                        height: root.blend(distance, 210, 155, 118)

                        // distance from the middle of the screen to the middle of this card
                        readonly property real away: distance < 1 ? 304 * distance : distance < 2 ? 304 + 224 * (distance - 1) : 528 + 194 * (distance - 2)
                        x: tray.width / 2 + (offset < 0 ? -away : away) - width / 2
                        y: tray.height - height - root.blend(distance, 56, 36, 22)
                        z: 1000 - Math.round(distance * 10)     // above the shade, middle one on top
                        visible: x + width > 0 && x < tray.width

                        ClippingRectangle {
                            anchors.fill: parent
                            radius: 20
                            color: "#1c1c1c"

                            Image {
                                anchors.fill: parent
                                // only load what is near the screen
                                source: card.distance < 9 ? card.fileUrl : ""
                                sourceSize.width: 680
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: 20
                            color: "transparent"
                            border.width: 1
                            border.color: "#30ffffff"
                        }

                        // accent frame fades in as a card reaches the middle
                        Rectangle {
                            anchors.fill: parent
                            radius: 20
                            color: "transparent"
                            border.width: 3
                            border.color: Theme.accent
                            opacity: Math.max(0, 1 - card.distance)
                        }

                        // tick on the wallpaper in use
                        Rectangle {
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.margins: 10
                            width: 22
                            height: 22
                            radius: 11
                            color: Theme.accent
                            visible: card.filePath === root.applied

                            Text {
                                anchors.centerIn: parent
                                text: "\uf00c"
                                color: "#0e0e0e"
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            // first click brings it to the middle, the second applies it
                            onClicked: {
                                if (card.selected)
                                    root.apply(card.index);
                                else
                                    root.current = card.index;
                            }
                        }
                    }
                }
            }
        }
    }
}
