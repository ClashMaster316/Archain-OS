import QtQuick
import Quickshell
import Quickshell.Io

// Update state, kept in the shell so closing the pill never loses it.
// popups/UpdatesPopup.qml shows it; update.sh does the work.
Scope {
    id: root

    signal finished()

    property string state: "checking"   // checking | ready | running | ok | fail
    property string output: ""
    property var packages: []
    property int missed: 0

    readonly property string script: Quickshell.env("HOME") + "/.config/quickshell/scripts/update.sh"
    readonly property int repoCount: packages.filter(p => !p.aur).length
    readonly property int aurCount: packages.length - repoCount

    // called each time the page is opened
    function refresh() {
        // an update may still be running from before
        statusProc.running = true;
        if (state !== "running") {
            state = "checking";
            listProc.running = true;
        }
    }

    function openTerminal() {
        terminal.running = true;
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
}
