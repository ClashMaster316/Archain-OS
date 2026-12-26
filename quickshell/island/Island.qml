import ".."
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import Quickshell.Widgets

// Contents of the island pill: a recording timer, "just plugged in", the current song, or the date.
// The pill sizes itself to this item's width, so changing mode reshapes it.
Item {
    id: root

    // the playing one, otherwise any player that's still open (paused)
    readonly property var player: {
        const list = Mpris.players.values;
        return list.find((p) => {
            return p.isPlaying;
        }) || list[0] || null;
    }
    property int recStart: 0 // 0 = not recording
    property int elapsed: 0
    property bool chargeFlash: false // true for a few seconds after plugging in
    readonly property var bat: UPower.displayDevice
    readonly property bool onBattery: UPower.onBattery
    readonly property int percent: bat ? Math.round(bat.percentage * 100) : 0
    readonly property string script: Quickshell.env("HOME") + "/.config/quickshell/scripts/screenshot.sh"
    readonly property string mode: recStart > 0 ? "rec" : chargeFlash ? "charge" : player ? "music" : "clock"

    // click on the island: stop a recording, otherwise play / pause
    function action() {
        if (recStart > 0) {
            Quickshell.execDetached(["sh", script, "stop"]);
            return ;
        }
        const p = player || Mpris.players.values[0];
        if (p && p.canTogglePlaying)
            p.togglePlaying();

    }

    function duration(s) {
        const pad = (n) => {
            return (n < 10 ? "0" : "") + n;
        };
        const h = Math.floor(s / 3600);
        return (h > 0 ? h + ":" : "") + pad(Math.floor(s / 60) % 60) + ":" + pad(s % 60);
    }

    implicitWidth: (mode === "rec" ? recRow : mode === "charge" ? chargeRow : mode === "music" ? musicRow : clockRow).implicitWidth
    implicitHeight: 36
    onOnBatteryChanged: {
        chargeFlash = !onBattery && bat !== null && bat.isLaptopBattery === true;
        if (chargeFlash)
            flashTimer.restart();

    }

    Timer {
        id: flashTimer

        interval: 4000
        onTriggered: root.chargeFlash = false
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    // ── Is something recording? Ask the screenshot script once a second ──
    Process {
        id: status

        command: ["sh", root.script, "status"]

        stdout: StdioCollector {
            onStreamFinished: {
                const parts = this.text.trim().split(" ");
                const now = Math.floor(Date.now() / 1000);
                root.recStart = parts[0] === "recording" ? (Number(parts[1]) || now) : 0;
                root.elapsed = root.recStart > 0 ? Math.max(0, now - root.recStart) : 0;
            }
        }

    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: status.running = true
    }

    // ── Idle: the date (the clock pill already shows the time) ───────────────────────────────────────────────────────
    Mode {
        id: clockRow

        current: root.mode === "clock"

        Label {
            text: "\uf073"
            color: Theme.accent
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 14
        }

        Label {
            text: Qt.formatDateTime(clock.date, "ddd d MMM")
            font.pixelSize: 14
        }

    }

    // ── Music ───────────────────────────────────────────────────────
    Mode {
        id: musicRow

        current: root.mode === "music"

        ClippingRectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 24
            height: 24
            radius: 12
            transform: Translate { x: -8 }    // move left; make the number bigger to move further
            color: Theme.glassHover

            Text {
                anchors.centerIn: parent
                visible: cover.status !== Image.Ready
                text: "\uf001"
                color: Theme.accent
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
            }

            Image {
                id: cover

                anchors.fill: parent
                source: root.player ? root.player.trackArtUrl : ""
                sourceSize: Qt.size(48, 48)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

        }

        Label {
            width: Math.min(implicitWidth, 200)
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: root.player ? (root.player.trackTitle || "Playing") : ""
            font.pixelSize: 13
        }

        // decorative bars: they move while music plays, but don't follow the audio
        Row {
            anchors.verticalCenter: parent.verticalCenter
            height: 16
            spacing: 3

            Repeater {
                model: [380, 520, 300, 460]

                delegate: Rectangle {
                    id: bar

                    required property int modelData

                    anchors.verticalCenter: parent.verticalCenter
                    width: 3
                    height: 4
                    radius: 1.5
                    color: Theme.accent

                    SequentialAnimation on height {
                        running: root.mode === "music" && root.player !== null && root.player.isPlaying                        
                        loops: Animation.Infinite

                        NumberAnimation {
                            to: 16
                            duration: bar.modelData
                            easing.type: Easing.InOutSine
                        }

                        NumberAnimation {
                            to: 4
                            duration: bar.modelData
                            easing.type: Easing.InOutSine
                        }

                    }

                }

            }

        }

    }

    // ── Just plugged in ─────────────────────────────────────────────
    Mode {
        id: chargeRow

        current: root.mode === "charge"

        Label {
            text: "\uf0e7"
            color: Theme.accent
            font.family: "JetBrainsMono Nerd Font"
        }

        Label {
            text: "Charging " + root.percent + "%"
            font.pixelSize: 14
        }

    }

    // ── Recording ───────────────────────────────────────────────────
    Mode {
        id: recRow

        current: root.mode === "rec"

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 11
            height: 11
            radius: 5.5
            color: "#ff5c5c"

            SequentialAnimation on opacity {
                running: root.mode === "rec"
                loops: Animation.Infinite

                NumberAnimation {
                    to: 0.3
                    duration: 700
                    easing.type: Easing.InOutSine
                }

                NumberAnimation {
                    to: 1
                    duration: 700
                    easing.type: Easing.InOutSine
                }

            }

        }

        Label {
            text: root.duration(root.elapsed)
        }

        Label {
            text: "REC"
            color: "#ff5c5c"
            font.pixelSize: 11
        }

    }

    component Label: Text {
        anchors.verticalCenter: parent.verticalCenter
        color: "#ffffff"
        font.family: "JetBrains Mono"
        font.pixelSize: 16
        font.weight: Font.DemiBold
    }

    component Mode: Row {
        property bool current: false

        anchors.centerIn: parent
        height: 36
        spacing: 10
        opacity: current ? 1 : 0
        scale: current ? 1 : 0.85
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: 260
                easing.type: Easing.OutCubic
            }

        }

        Behavior on scale {
            NumberAnimation {
                duration: 320
                easing.type: Easing.OutBack
            }

        }

    }

}
