import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import ".."

// Update popup under the pill. The update itself runs outside the shell (see update.sh),
// so closing this popup never interrupts it.
Scope {
    id: root

    signal finished()

    property bool open: false
    property string state: "checking"   // checking | ready | running | ok | fail
    property string output: ""
    property var packages: []
    property int missed: 0

    readonly property string script: Quickshell.env("HOME") + "/.config/quickshell/scripts/update.sh"
    readonly property int repoCount: packages.filter(p => !p.aur).length
    readonly property int aurCount: packages.length - repoCount

    function toggle() {
        open = !open;
        if (open) {
            // an update may still be running from before
            statusProc.running = true;
            if (state !== "running") {
                state = "checking";
                listProc.running = true;
            }
        }
    }

    function start() {
        state = "running";
        output = "";
        missed = 0;
        Quickshell.execDetached(["sh", script, "start"]);
    }

    Process {
        id: listProc
        command: ["sh", root.script, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.packages = this.text.split("\n").filter(l => l !== "").map(l => {
                    return { "aur": l.startsWith("aur "), "text": l.slice(l.indexOf(" ") + 1) };
                });
                if (root.state === "checking")
                    root.state = "ready";
            }
        }
    }

    Process {
        id: statusProc
        command: ["sh", root.script, "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                const cut = this.text.indexOf("\n");
                const now = this.text.slice(0, cut);
                const text = this.text.slice(cut + 1).trim();

                if (now === "running") {
                    root.state = "running";
                    root.output = text;
                } else if (root.state === "running") {
                    // give it a moment to start before calling it a failure
                    if (now === "idle" && ++root.missed < 4)
                        return;
                    root.state = now === "ok" ? "ok" : "fail";
                    root.output = text;
                    root.finished();
                }
            }
        }
    }

    Timer {
        interval: 600
        repeat: true
        running: root.state === "running"
        onTriggered: statusProc.running = true
    }

    // the terminal is only for AUR packages, or when something needs an answer
    Process {
        id: terminal
        command: ["kitty", "--title", "System update", "sh", root.script, "terminal"]
        onExited: {
            root.state = "checking";
            listProc.running = true;
            root.finished();
        }
    }

    PanelWindow {
        id: win

        visible: root.open || card.opacity > 0.001
        color: "transparent"
        implicitWidth: 480
        implicitHeight: 440       // room below the card for the slide
        exclusionMode: ExclusionMode.Ignore
        anchors.top: true
        margins.top: 54
        WlrLayershell.layer: WlrLayer.Top      // stays below the password prompt
        WlrLayershell.namespace: "updates"
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        mask: Region {
            item: card
        }

        // blur only once the card is visible, so no empty blurred box flashes
        BackgroundEffect.blurRegion: card.opacity > 0.6 ? blurShape : null

        Region {
            id: blurShape
            item: card
            radius: card.radius
        }

        Rectangle {
            id: card

            width: parent.width
            height: 420
            y: root.open ? 0 : 16
            radius: 28
            color: Theme.glass
            border.width: 1
            border.color: "#30ffffff"
            opacity: root.open ? 1 : 0
            focus: true
            Keys.onEscapePressed: root.open = false

            Behavior on opacity { NumberAnimation { duration: 160 } }
            Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

            Text {
                x: 22
                y: 18
                width: parent.width - 70
                elide: Text.ElideRight
                text: root.state === "checking" ? "Checking for updates…"
                    : root.state === "running" ? "Updating…"
                    : root.state === "ok" ? "Update finished"
                    : root.state === "fail" ? "Update did not finish"
                    : root.packages.length === 0 ? "Everything is up to date"
                    : root.packages.length + (root.packages.length === 1 ? " update" : " updates")
                color: root.state === "fail" ? "#ff5c5c" : "#ffffff"
                font.family: "JetBrains Mono"
                font.pixelSize: 16
                font.weight: Font.Bold
            }

            Text {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 18
                text: "\u00d7"
                color: closeMouse.containsMouse ? Theme.accent : "#999999"
                font.pixelSize: 20

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    anchors.margins: -8
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.open = false
                }
            }

            // the list before updating, the live output afterwards
            Rectangle {
                x: 16
                y: 54
                width: parent.width - 32
                height: parent.height - 54 - 66
                radius: 16
                color: Theme.glassDark

                Flickable {
                    id: flick

                    anchors.fill: parent
                    anchors.margins: 12
                    clip: true
                    contentHeight: body.height
                    boundsBehavior: Flickable.StopAtBounds

                    Text {
                        id: body

                        width: flick.width
                        text: root.state === "running" || root.state === "ok" || root.state === "fail"
                              ? root.output
                              : root.packages.map(p => (p.aur ? "[AUR] " : "") + p.text).join("\n")
                        textFormat: Text.PlainText
                        wrapMode: Text.WrapAnywhere
                        color: "#dddddd"
                        font.family: "JetBrains Mono"
                        font.pixelSize: 11

                        // follow the newest output
                        onHeightChanged: {
                            if (root.state === "running" || root.state === "fail" || root.state === "ok")
                                flick.contentY = Math.max(0, height - flick.height);
                            else
                                flick.contentY = 0;
                        }
                    }
                }
            }

            Row {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 16
                spacing: 10

                Rectangle {
                    visible: root.state !== "running" && (root.aurCount > 0 || root.state === "fail")
                    width: terminalLabel.implicitWidth + 30
                    height: 36
                    radius: 18
                    color: terminalMouse.containsMouse ? Theme.glassHover : Theme.glassDark

                    Text {
                        id: terminalLabel
                        anchors.centerIn: parent
                        text: root.state === "fail" ? "Open in terminal" : "AUR in terminal (" + root.aurCount + ")"
                        color: "#ffffff"
                        font.family: "JetBrains Mono"
                        font.pixelSize: 12
                    }

                    MouseArea {
                        id: terminalMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: terminal.running = true
                    }
                }

                Rectangle {
                    visible: root.state === "ready" && root.repoCount > 0
                    width: updateLabel.implicitWidth + 36
                    height: 36
                    radius: 18
                    color: updateMouse.containsMouse ? Theme.accentHover : Theme.accent

                    Text {
                        id: updateLabel
                        anchors.centerIn: parent
                        text: "Update"
                        color: "#0e0e0e"
                        font.family: "JetBrains Mono"
                        font.pixelSize: 13
                        font.weight: Font.Bold
                    }

                    MouseArea {
                        id: updateMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.start()
                    }
                }
            }
        }
    }
}
