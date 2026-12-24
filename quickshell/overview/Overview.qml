import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import ".."

// Workspace overview:  qs ipc call overview toggle
// Drag a window to another workspace. Click a window to focus it, click empty space in a
// workspace to go there, middle-click a window to close it. Keys 1-9, 0 jump; arrows + Enter or scroll to choose; Esc closes.
Scope {
    id: root

    property bool open: false
    property bool loaded: false         // windows exist only while the overview is on screen
    property bool zooming: false        // leaving by diving into a workspace
    property int selected: 1            // highlighted workspace
    property var hoverTile: null        // window under the pointer
    readonly property string hoverTitle: hoverTile ? hoverTile.modelData.title : ""
    property int hoverWs: -1            // workspace under the window being dragged

    readonly property int columns: 5
    readonly property int count: 10
    readonly property int gap: 14

    function show() {
        if (open)
            return;
        const mon = Hyprland.focusedMonitor;
        const screen = Quickshell.screens.find(s => mon && s.name === mon.name);
        if (screen)
            win.screen = screen;
        Hyprland.refreshMonitors();
        Hyprland.refreshWorkspaces();
        Hyprland.refreshToplevels();
        hoverWs = -1;
        hoverTile = null;
        selected = Math.max(1, Math.min(count, Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1));
        unloadTimer.stop();
        zooming = false;
        loaded = true;
        open = true;
        keys.forceActiveFocus();
    }

    function hide() {
        open = false;
        unloadTimer.restart();
    }

    // move the highlight, staying on the grid
    function step(by) {
        const next = selected + by;
        if (next >= 1 && next <= count)
            selected = next;
    }

    function goTo(ws) {
        selected = ws;
        zooming = true;
        hide();
        Hyprland.dispatch('hl.dsp.focus({ workspace = "' + ws + '" })');
    }

    function focusWindow(address) {
        hide();
        focusTimer.address = address;
        focusTimer.restart();
    }

    function moveWindow(address, ws) {
        Hyprland.dispatch('hl.dsp.window.move({ workspace = ' + ws + ', window = "address:0x' + address + '", follow = false })');
        refreshTimer.restart();
    }

    function closeWindow(address) {
        Hyprland.dispatch('hl.dsp.window.close({ window = "address:0x' + address + '" })');
        refreshTimer.restart();
    }

    // keep the windows until the closing animation has finished
    Timer {
        id: unloadTimer
        interval: 360
        onTriggered: root.loaded = false
    }

    // wait until the overview has let go of the keyboard before focusing
    Timer {
        id: focusTimer
        property string address: ""
        interval: 250
        onTriggered: Hyprland.dispatch('hl.dsp.focus({ window = "address:0x' + address + '" })')
    }

    // the layout changes a moment after a move; read the new positions then
    Timer {
        id: refreshTimer
        interval: 150
        onTriggered: Hyprland.refreshToplevels()
    }

    IpcHandler {
        target: "overview"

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
        WlrLayershell.namespace: "overview"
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
            color: "#8c000000"
            opacity: root.open ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: root.open ? 220 : 340; easing.type: root.open ? Easing.OutCubic : Easing.InQuad }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.hide()
                onWheel: wheel => {
                    if (wheel.angleDelta.y !== 0)
                        root.step(wheel.angleDelta.y < 0 ? 1 : -1);
                }
            }

            Item {
                id: keys

                focus: true

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape)
                        root.hide();
                    else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab)
                        root.step(-1);
                    else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab)
                        root.step(1);
                    else if (event.key === Qt.Key_Up)
                        root.step(-root.columns);
                    else if (event.key === Qt.Key_Down)
                        root.step(root.columns);
                    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                        root.goTo(root.selected);
                    else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9)
                        root.goTo(event.key - Qt.Key_0);
                    else if (event.key === Qt.Key_0)
                        root.goTo(10);
                    else
                        return;
                    event.accepted = true;
                }
            }

            Item {
                id: grid

                // shape of one workspace = shape of the monitor
                readonly property var mon: Hyprland.focusedMonitor
                readonly property real aspect: mon && mon.width > 0 ? mon.height / mon.width : 9 / 16
                readonly property int rows: Math.ceil(root.count / root.columns)
                readonly property real cellW: Math.min((backdrop.width * 0.94 - root.gap * (root.columns - 1)) / root.columns,
                                                       (backdrop.height * 0.8 / rows - root.gap) / aspect)
                readonly property real cellH: cellW * aspect

                function cellX(i) { return (i % root.columns) * (cellW + root.gap); }
                function cellY(i) { return Math.floor(i / root.columns) * (cellH + root.gap); }

                function workspaceAt(x, y) {
                    for (let i = 0; i < root.count; i++) {
                        if (x >= cellX(i) && x <= cellX(i) + cellW && y >= cellY(i) && y <= cellY(i) + cellH)
                            return i + 1;
                    }
                    return -1;
                }

                anchors.centerIn: parent
                width: root.columns * (cellW + root.gap) - root.gap
                height: rows * (cellH + root.gap) - root.gap
                // dives into the chosen workspace on the way out
                property real zoom: root.open || !root.zooming ? 1 : 1.35

                Behavior on zoom {
                    NumberAnimation { duration: 320; easing.type: Easing.OutCubic }
                }

                transform: Scale {
                    origin.x: grid.cellX(root.selected - 1) + grid.cellW / 2
                    origin.y: grid.cellY(root.selected - 1) + grid.cellH / 2
                    xScale: grid.zoom
                    yScale: grid.zoom
                }

                // the workspaces
                Repeater {
                    id: cells

                    model: root.count

                    delegate: Rectangle {
                        id: cell

                        required property int index
                        readonly property int ws: index + 1
                        readonly property bool current: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === ws

                        // how close this cell is to the highlighted one (0 = it is the one)
                        readonly property int distance: Math.abs(index % root.columns - (root.selected - 1) % root.columns)
                                                        + Math.abs(Math.floor(index / root.columns) - Math.floor((root.selected - 1) / root.columns))

                        // the windows in this cell copy these two, so they move with it
                        property real grow: distance === 0 ? 1.08 : distance === 1 ? 0.99 : 0.95
                        property real reveal: root.open ? 1 : 0
                        // top row comes in from the top edge, bottom row from the bottom edge
                        // (stays put when you dive into a workspace instead of closing)
                        readonly property real rise: root.zooming ? 0 : (1 - reveal) * backdrop.height * 0.55 * (index < root.columns ? -1 : 1)

                        Behavior on grow {
                            NumberAnimation { duration: 320; easing.type: Easing.OutBack; easing.overshoot: 1.6 }
                        }

                        // cells arrive column by column
                        Behavior on reveal {
                            SequentialAnimation {
                                PauseAnimation { duration: root.open ? (cell.index % root.columns) * 35 : 0 }
                                NumberAnimation {
                                    duration: root.open ? 420 : 280
                                    easing.type: root.open ? Easing.OutBack : Easing.InCubic
                                    easing.overshoot: 0.8
                                }
                            }
                        }

                        x: grid.cellX(index)
                        y: grid.cellY(index) + rise
                        width: grid.cellW
                        height: grid.cellH
                        scale: grow
                        opacity: Math.min(1, reveal)
                        radius: 18
                        color: root.hoverWs === ws ? Theme.glassHover : Theme.glass
                        border.width: 1
                        border.color: current ? Theme.accent : "#30ffffff"

                        Text {
                            anchors.centerIn: parent
                            text: cell.ws
                            color: cell.distance === 0 ? Theme.accent : "#40ffffff"
                            font.family: "JetBrains Mono"
                            font.pixelSize: cell.distance === 0 ? 42 : 30
                            font.weight: Font.Bold

                            Behavior on font.pixelSize { NumberAnimation { duration: 200 } }
                            Behavior on color { ColorAnimation { duration: 200 } }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onPositionChanged: root.selected = cell.ws
                            onClicked: root.goTo(cell.ws)
                        }
                    }
                }

                // highlight that glides between workspaces, or jumps to the drop target
                Rectangle {
                    readonly property int target: root.hoverWs > 0 ? root.hoverWs : root.selected
                    readonly property var cell: cells.count >= target ? cells.itemAt(target - 1) : null

                    z: 5
                    x: grid.cellX(target - 1) - 3
                    property real restY: grid.cellY(target - 1) - 3
                    y: restY + (cell ? cell.rise : 0)
                    width: grid.cellW + 6
                    height: grid.cellH + 6
                    scale: cell ? cell.grow : 1
                    opacity: cell ? Math.min(1, cell.reveal) : 0
                    radius: 21
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.accent

                    Behavior on x { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                    Behavior on restY { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                }

                // the windows, in one layer above all workspaces so they can be dragged across
                Repeater {
                    model: root.loaded ? Hyprland.toplevels : null

                    delegate: Item {
                        id: tile

                        required property var modelData

                        readonly property var info: modelData.lastIpcObject
                        readonly property int realWs: modelData.workspace ? modelData.workspace.id : -1
                        property int pendingWs: -1      // where it was just dropped, until Hyprland confirms
                        readonly property int ws: pendingWs > 0 ? pendingWs : realWs
                        readonly property var mon: modelData.workspace && modelData.workspace.monitor ? modelData.workspace.monitor : grid.mon
                        readonly property bool valid: ws >= 1 && ws <= root.count && !!info && !!info.size && !!mon
                        readonly property var cell: valid && cells.count >= ws ? cells.itemAt(ws - 1) : null

                        // place and size inside the cell
                        readonly property real ratio: valid ? grid.cellW / (mon.width / mon.scale) : 0
                        property real rx: valid ? Math.max(0, (info.at[0] - mon.x) * ratio) : 0
                        property real ry: valid ? Math.max(0, (info.at[1] - mon.y) * ratio) : 0
                        property real rw: valid ? Math.min(grid.cellW, info.size[0] * ratio) : 0
                        property real rh: valid ? Math.min(grid.cellH, info.size[1] * ratio) : 0

                        // settle smoothly when Hyprland re-tiles
                        Behavior on rx { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
                        Behavior on ry { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
                        Behavior on rw { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
                        Behavior on rh { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

                        // the same spot after the cell has grown and risen
                        readonly property real grow: cell ? cell.grow : 1
                        readonly property real homeX: cell ? grid.cellX(ws - 1) + grid.cellW / 2 + (rx - grid.cellW / 2) * grow : 0
                        readonly property real homeY: cell ? grid.cellY(ws - 1) + cell.rise + grid.cellH / 2 + (ry - grid.cellH / 2) * grow : 0

                        // offset while dragging; springs back to zero when let go
                        property real dx: 0
                        property real dy: 0
                        property bool springy: true
                        property bool closing: false

                        Behavior on dx {
                            enabled: tile.springy
                            NumberAnimation { duration: 380; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
                        }
                        Behavior on dy {
                            enabled: tile.springy
                            NumberAnimation { duration: 380; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
                        }

                        onRealWsChanged: pendingWs = -1

                        visible: valid
                        x: homeX + dx
                        y: homeY + dy
                        z: grab.dragging ? 20 : (valid && info.floating ? 2 : 1)
                        width: rw * grow
                        height: rh * grow
                        opacity: closing ? 0 : (cell ? Math.min(1, cell.reveal) : 0)
                        scale: closing ? 0.3 : grab.dragging ? 1.12 : grab.containsMouse ? 1.05 : 1
                        rotation: grab.dragging ? Math.max(-5, Math.min(5, dx / 40)) : 0

                        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
                        Behavior on rotation { NumberAnimation { duration: 160 } }

                        // if the move never happens, show the window where it really is
                        Timer {
                            interval: 1000
                            running: tile.pendingWs > 0
                            onTriggered: tile.pendingWs = -1
                        }

                        Timer {
                            id: closeTimer
                            interval: 180
                            onTriggered: root.closeWindow(tile.modelData.address)
                        }

                        // bring it back if the app refused to close (unsaved work, for example)
                        Timer {
                            interval: 900
                            running: tile.closing
                            onTriggered: tile.closing = false
                        }

                        ClippingRectangle {
                            anchors.fill: parent
                            radius: 9
                            color: "#1c1c1c"

                            ScreencopyView {
                                id: preview
                                anchors.fill: parent
                                captureSource: tile.valid ? tile.modelData.wayland : null
                                live: root.open
                            }

                            // shown until the first frame arrives
                            Text {
                                anchors.centerIn: parent
                                width: parent.width - 12
                                visible: !preview.hasContent
                                text: tile.modelData.title
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                horizontalAlignment: Text.AlignHCenter
                                color: "#ffffff"
                                font.family: "JetBrains Mono"
                                font.pixelSize: 11
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            color: "transparent"
                            radius: 9
                            border.width: grab.containsMouse || grab.dragging ? 2 : 1
                            border.color: grab.containsMouse || grab.dragging ? Theme.accent : "#40ffffff"
                        }

                        MouseArea {
                            id: grab

                            property bool dragging: false
                            property point start

                            onEntered: root.hoverTile = tile
                            // only clear it if another window hasn't taken over already
                            onExited: {
                                if (root.hoverTile === tile)
                                    root.hoverTile = null;
                            }

                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            cursorShape: dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor

                            onPressed: mouse => start = mapToItem(grid, mouse.x, mouse.y)
                            onPositionChanged: mouse => {
                                root.hoverTile = tile;
                                if (!(pressedButtons & Qt.LeftButton)) {
                                    root.selected = tile.ws;
                                    return;
                                }
                                const p = mapToItem(grid, mouse.x, mouse.y);
                                if (!dragging && Math.hypot(p.x - start.x, p.y - start.y) < 8)
                                    return;
                                dragging = true;
                                tile.springy = false;
                                tile.dx = p.x - start.x;
                                tile.dy = p.y - start.y;
                                root.hoverWs = grid.workspaceAt(p.x, p.y);
                            }
                            onReleased: mouse => {
                                if (!dragging) {
                                    if (mouse.button === Qt.MiddleButton) {
                                        tile.closing = true;
                                        closeTimer.restart();
                                    } else {
                                        root.selected = tile.ws;
                                        root.zooming = true;
                                        root.focusWindow(tile.modelData.address);
                                    }
                                    return;
                                }
                                release(root.hoverWs);
                            }
                            onCanceled: release(-1)

                            function release(target) {
                                dragging = false;
                                root.hoverWs = -1;
                                if (target > 0 && target !== tile.ws) {
                                    // jump the home spot to the new cell but stay under the cursor, then glide in
                                    const fromX = tile.x;
                                    const fromY = tile.y;
                                    tile.pendingWs = target;
                                    tile.dx = fromX - tile.homeX;
                                    tile.dy = fromY - tile.homeY;
                                    root.selected = target;
                                    root.moveWindow(tile.modelData.address, target);
                                }
                                tile.springy = true;
                                tile.dx = 0;
                                tile.dy = 0;
                            }
                        }
                    }
                }
            }

            // title of the hovered window, above the workspaces
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: grid.top
                anchors.bottomMargin: 24
                width: Math.min(heading.implicitWidth + 32, grid.width)
                height: 34
                radius: 17
                color: "#e00e0e0e"
                border.width: 1
                border.color: "#30ffffff"
                opacity: root.open && root.hoverTitle !== "" ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: 150 } }

                Text {
                    id: heading
                    anchors.centerIn: parent
                    width: Math.min(implicitWidth, parent.width - 24)
                    text: root.hoverTitle
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: "#ffffff"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 13
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: grid.bottom
                anchors.topMargin: 24
                text: "Drag to move  ·  Click to open  ·  Middle-click to close  ·  Esc"
                opacity: root.open ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 300 } }
                color: "#999999"
                font.family: "JetBrains Mono"
                font.pixelSize: 12
            }
        }
    }
}
