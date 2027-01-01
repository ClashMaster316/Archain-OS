import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import ".."

// Alt + Tab switcher. Hold Alt, tap Tab (Shift+Tab goes back), let go to switch.
// Left / Right also move, Esc cancels, middle-click closes a window.
Scope {
    id: root

    property bool open: false
    property bool revealed: false     // stays hidden for a moment, so a quick tap doesn't flash
    property int current: 0
    property var windows: []          // snapshot taken when the switcher opens
    property var recent: []           // window addresses, most recently used first
    property double releasedAt: 0

    Connections {
        target: Hyprland

        function onActiveToplevelChanged() {
            const t = Hyprland.activeToplevel;
            if (t)
                root.recent = [t.address].concat(root.recent.filter(a => a !== t.address));
        }
    }

    Component.onCompleted: Hyprland.refreshToplevels()

    function rank(t) {
        if (Hyprland.activeToplevel && t.address === Hyprland.activeToplevel.address)
            return -1;
        const i = recent.indexOf(t.address);
        if (i >= 0)
            return i;
        const info = t.lastIpcObject;
        return 1000 + (info && info.focusHistoryID !== undefined ? info.focusHistoryID : 999);
    }

    function cycle(by) {
        if (open) {
            current = (current + by + windows.length) % windows.length;
            return;
        }
        const list = Hyprland.toplevels.values.slice().sort((a, b) => rank(a) - rank(b));
        if (list.length === 0)
            return;

        const mon = Hyprland.focusedMonitor;
        const screen = Quickshell.screens.find(s => mon && s.name === mon.name);
        if (screen)
            win.screen = screen;

        windows = list;
        current = list.length > 1 ? (by > 0 ? 1 : list.length - 1) : 0;
        open = true;
        revealTimer.restart();
        keys.forceActiveFocus();

        // Alt was already let go before we got here: switch straight away
        if (Date.now() - releasedAt < 200)
            choose();
    }

    function cancel() {
        open = false;
        revealed = false;
        revealTimer.stop();
    }

    function choose() {
        const t = windows[current];
        cancel();
        if (t) {
            focusTimer.address = t.address;
            focusTimer.restart();
        }
    }

    function release() {
        if (open)
            choose();
        else
            releasedAt = Date.now();
    }

    Timer {
        id: revealTimer
        interval: 60
        onTriggered: root.revealed = true
    }

    // wait until the switcher has given the keyboard back
    Timer {
        id: focusTimer
        property string address: ""
        interval: 60
        onTriggered: Hyprland.dispatch('hl.dsp.focus({ window = "address:0x' + address + '" })')
    }

    IpcHandler {
        target: "alttab"

        function next(): void { root.cycle(1); }
        function prev(): void { root.cycle(-1); }
        function select(): void { root.release(); }
    }

    PanelWindow {
        id: win

        visible: root.open || panel.opacity > 0.001
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "alttab"
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        BackgroundEffect.blurRegion: root.revealed ? blurShape : null

        Region {
            id: blurShape
            item: panel
            radius: panel.radius
        }

        Item {
            anchors.fill: parent

            MouseArea {
                anchors.fill: parent
                onClicked: root.cancel()
            }

            Item {
                id: keys
                focus: true

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape)
                        root.cancel();
                    else if (event.key === Qt.Key_Left)
                        root.cycle(-1);
                    else if (event.key === Qt.Key_Right)
                        root.cycle(1);
                    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                        root.choose();
                    else
                        return;
                    event.accepted = true;
                }
                Keys.onReleased: event => {
                    if (event.key === Qt.Key_Alt)
                        root.release();
                }
            }

            Rectangle {
                id: panel

                readonly property int cardW: 240
                readonly property int spacing: 12

                anchors.centerIn: parent
                width: Math.min(root.windows.length * (cardW + spacing) - spacing + 40, parent.width - 60)
                height: 250
                radius: 28
                color: Theme.glass
                border.width: 1
                border.color: "#30ffffff"
                opacity: root.revealed ? 1 : 0
                scale: root.revealed ? 1 : 0.98

                Behavior on opacity { NumberAnimation { duration: 60 } }
                Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

                MouseArea {
                    anchors.fill: parent
                }

                ListView {
                    id: list

                    x: 20
                    y: 20
                    width: parent.width - 40
                    height: 180
                    orientation: ListView.Horizontal
                    spacing: panel.spacing
                    interactive: false
                    clip: true
                    model: root.windows
                    currentIndex: root.current
                    // keeps the selected card in view when there are many windows
                    highlightRangeMode: ListView.ApplyRange
                    preferredHighlightBegin: (width - panel.cardW) / 2
                    preferredHighlightEnd: (width + panel.cardW) / 2
                    highlightMoveDuration: 90
                    highlightMoveVelocity: -1

                    highlight: Rectangle {
                        radius: 18
                        color: Theme.glassHover
                        border.width: 2
                        border.color: Theme.accent
                    }

                    delegate: Item {
                        id: card

                        required property int index
                        required property var modelData
                        readonly property bool selected: index === root.current

                        width: panel.cardW
                        height: list.height
                        z: 1

                        ClippingRectangle {
                            anchors.centerIn: parent
                            width: preview.hasContent ? preview.width : parent.width - 20
                            height: preview.hasContent ? preview.height : parent.height - 20
                            radius: 10
                            color: "#1c1c1c"
                            scale: card.selected ? 1 : 0.9
                            opacity: card.selected ? 1 : 0.65

                            Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
                            Behavior on opacity { NumberAnimation { duration: 70 } }

                            ScreencopyView {
                                id: preview
                                anchors.centerIn: parent
                                constraintSize: Qt.size(panel.cardW - 20, list.height - 20)
                                captureSource: root.open && card.modelData ? card.modelData.wayland : null
                                live: root.open
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: !preview.hasContent
                                text: "\uf2d0"
                                color: Theme.accent
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 30
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            cursorShape: Qt.PointingHandCursor
                            onPositionChanged: root.current = card.index
                            onClicked: mouse => {
                                if (mouse.button === Qt.MiddleButton) {
                                    Hyprland.dispatch('hl.dsp.window.close({ window = "address:0x' + card.modelData.address + '" })');
                                    root.cancel();
                                    return;
                                }
                                root.current = card.index;
                                root.choose();
                            }
                        }
                    }
                }

                // title and workspace of the selected window
                Text {
                    readonly property var t: root.windows[root.current] || null

                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 214
                    width: Math.min(implicitWidth, parent.width - 40)
                    text: t ? t.title + (t.workspace ? "   ·   " + t.workspace.name : "") : ""
                    textFormat: Text.PlainText
                    elide: Text.ElideMiddle
                    color: "#ffffff"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 12
                }
            }
        }
    }
}
