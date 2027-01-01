import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import ".."

// One toast that slides in from the top right corner. A newer one replaces it.
// The history stays in the notification center; this is only the pop-up.
Scope {
    id: root

    property var shell: null
    property var note: null          // { nid, appName, appIcon, desktopEntry, summary, body, image, urgency, actions }
    property bool open: false
    readonly property int timeout: 5000

    function show(data) {
        const mon = Hyprland.focusedMonitor;
        const screen = Quickshell.screens.find(s => mon && s.name === mon.name);
        if (screen)
            win.screen = screen;

        open = false;
        drop.enabled = false;
        card.progress = 0;           // start hidden again so every new one slides in
        drop.enabled = true;
        note = data;
        // setting progress by hand removed its binding, so put it back
        card.progress = Qt.binding(() => root.open ? 1 : 0);
        open = true;
        if (data.urgency < 2)        // 2 = critical: stays until you close it
            hideTimer.restart();
        else
            hideTimer.stop();
    }

    function hide() {
        open = false;
        hideTimer.stop();
    }

    // called when the app or the notification center closes a notification
    function remove(nid) {
        if (note && note.nid === nid)
            hide();
    }

    function iconSource(n) {
        if (!n)
            return "";
        if (n.image !== "")
            return n.image;
        const names = [n.appIcon, n.desktopEntry, n.appName.toLowerCase()];
        for (const c of names) {
            if (c === "")
                continue;
            if (c.startsWith("/"))
                return "file://" + c;
            if (c.startsWith("file://") || c.startsWith("image://"))
                return c;
            const p = Quickshell.iconPath(c, true);
            if (p !== "")
                return p;
        }
        return "";
    }

    readonly property var actionList: note ? JSON.parse(note.actions) : []

    Timer {
        id: hideTimer
        interval: root.timeout
        onTriggered: root.hide()
    }

    PanelWindow {
        id: win

        visible: root.open || card.progress > 0.001
        color: "transparent"
        readonly property int edgeMargin: 14   // gap to the screen edge

        implicitWidth: 380 + edgeMargin
        implicitHeight: 240
        exclusionMode: ExclusionMode.Ignore
        anchors {
            top: true
            right: true
        }
        margins.top: 10
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "toasts"

        mask: Region {
            item: card
        }

        BackgroundEffect.blurRegion: Region {
            item: card
            radius: card.radius
        }

        Rectangle {
            id: card

            property real progress: root.open ? 1 : 0

            Behavior on progress {
                id: drop

                NumberAnimation {
                    duration: 380
                    easing.type: Easing.OutCubic
                }
            }

            width: parent.width - win.edgeMargin
            height: content.implicitHeight + 28
            x: (1 - progress) * parent.width      // fully off screen when hidden
            radius: 20
            color: Theme.glass
            border.width: 1
            border.color: root.note && root.note.urgency === 2 ? Theme.accent : "#30ffffff"

            HoverHandler {
                // reading it: don't let it disappear
                onHoveredChanged: {
                    if (hovered)
                        hideTimer.stop();
                    else if (root.open && root.note.urgency < 2)
                        hideTimer.restart();
                }
            }

            // click the card: run the app's default action
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (root.actionList.some(a => a.id === "default"))
                        root.shell.invokeNotif(root.note.nid, "default");
                    root.hide();
                }
            }

            Image {
                id: icon
                x: 14
                y: 14
                width: visible ? 40 : 0
                height: 40
                source: root.iconSource(root.note)
                sourceSize: Qt.size(80, 80)
                fillMode: Image.PreserveAspectFit
                visible: source.toString() !== ""
            }

            Column {
                id: content
                x: icon.visible ? 66 : 14
                y: 14
                width: card.width - x - 14
                spacing: 4

                Text {
                    width: parent.width - 24
                    text: root.note ? root.note.summary : ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: "#ffffff"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    text: root.note ? root.note.body : ""
                    textFormat: Text.StyledText
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    color: "#bbbbbb"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 12
                }

                Row {
                    spacing: 8
                    topPadding: visible ? 4 : 0
                    visible: root.actionList.some(a => a.id !== "default")

                    Repeater {
                        model: root.actionList.filter(a => a.id !== "default").slice(0, 3)

                        delegate: Rectangle {
                            required property var modelData

                            width: Math.min(label.implicitWidth + 20, 95)
                            height: 26
                            radius: 13
                            color: actionMouse.containsMouse ? Theme.glassHover : Theme.glassDark

                            Text {
                                id: label
                                anchors.centerIn: parent
                                width: Math.min(implicitWidth, parent.width - 12)
                                elide: Text.ElideRight
                                text: parent.modelData.text
                                color: Theme.accent
                                font.family: "JetBrains Mono"
                                font.pixelSize: 11
                            }

                            MouseArea {
                                id: actionMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.shell.invokeNotif(root.note.nid, parent.modelData.id);
                                    root.hide();
                                }
                            }
                        }
                    }
                }
            }

            // close: also removes it from the notification center
            Text {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 14
                text: "\u00d7"
                color: closeMouse.containsMouse ? Theme.accent : "#999999"
                font.pixelSize: 18

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    anchors.margins: -8
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const nid = root.note.nid;
                        root.hide();
                        root.shell.dismissNotif(nid);
                    }
                }
            }
        }
    }
}
