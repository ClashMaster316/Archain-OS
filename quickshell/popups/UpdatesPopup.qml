import ".."
import QtQuick

// The update page inside the expanding pill
Item {
    id: panel

    property var shell: null
    readonly property var ctl: shell ? shell.updates : null
    readonly property string phase: ctl ? ctl.state : "checking"
    readonly property bool showsOutput: phase === "running" || phase === "ok" || phase === "fail"

    // is there anything to click? if not, the list reaches the bottom
    readonly property bool hasButtons: ctl !== null && phase !== "running"
                                       && (ctl.aurCount > 0 || phase === "fail" || (phase === "ready" && ctl.repoCount > 0))

    implicitWidth: 420
    implicitHeight: 360

    onShellChanged: {
        if (ctl)
            ctl.refresh();
    }

    Text {
        id: title
        x: 4
        y: 6
        width: parent.width - 8
        elide: Text.ElideRight
        text: panel.phase === "checking" ? "Checking for updates…"
            : panel.phase === "running" ? "Updating…"
            : panel.phase === "ok" ? "Update finished"
            : panel.phase === "fail" ? "Update did not finish"
            : panel.ctl.packages.length === 0 ? "Everything is up to date"
            : panel.ctl.packages.length + (panel.ctl.packages.length === 1 ? " update" : " updates")
        color: panel.phase === "fail" ? "#ff5c5c" : "#ffffff"
        font.family: "JetBrains Mono"
        font.pixelSize: 15
        font.weight: Font.Bold
    }

    // the list before updating, the live output afterwards
    Rectangle {
        anchors.top: title.bottom
        anchors.topMargin: 12
        anchors.bottom: buttons.top
        anchors.bottomMargin: panel.hasButtons ? 10 : 0
        width: parent.width
        radius: 16
        color: Theme.glassDark
        border.width: 1
        border.color: "#1affffff"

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
                text: !panel.ctl ? ""
                    : panel.showsOutput ? panel.ctl.output
                    : panel.ctl.packages.map(p => (p.aur ? "[AUR] " : "") + p.text).join("\n")
                textFormat: Text.PlainText
                wrapMode: Text.WrapAnywhere
                color: "#dddddd"
                font.family: "JetBrains Mono"
                font.pixelSize: 11

                // follow the newest output
                onHeightChanged: flick.contentY = panel.showsOutput ? Math.max(0, height - flick.height) : 0
            }
        }
    }

    Row {
        id: buttons
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: panel.hasButtons ? 36 : 0
        visible: panel.hasButtons
        spacing: 10

        Rectangle {
            visible: panel.ctl !== null && panel.phase !== "running" && (panel.ctl.aurCount > 0 || panel.phase === "fail")
            width: terminalLabel.implicitWidth + 30
            height: 36
            radius: 18
            color: terminalMouse.containsMouse ? Theme.glassHover : Theme.glassDark

            Text {
                id: terminalLabel
                anchors.centerIn: parent
                text: panel.phase === "fail" || !panel.ctl ? "Open in terminal" : "AUR in terminal (" + panel.ctl.aurCount + ")"
                color: "#ffffff"
                font.family: "JetBrains Mono"
                font.pixelSize: 12
            }

            MouseArea {
                id: terminalMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: panel.ctl.openTerminal()
            }
        }

        Rectangle {
            visible: panel.ctl !== null && panel.phase === "ready" && panel.ctl.repoCount > 0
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
                onClicked: panel.ctl.start()
            }
        }
    }
}
