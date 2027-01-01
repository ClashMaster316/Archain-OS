import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Notifications
import Quickshell.Wayland
import "alttab"
import "applauncher"
import "battery"
import "cheatsheet"
import "island"
import "lockscreen"
import "osd"
import "overview"
import "powermenu"
import "toasts"
import "wallpaper"

ShellRoot {
    // is the popup window mapped

    id: root

    // ── Popup state ─────────────────────────────────────────────────
    property string activePopup: ""
    // popup the user wants open ("" = none)
    property string shownPopup: ""
    // popup whose content is on screen (kept alive while closing)
    property bool popupVisible: false
    // Horizontal page transition between popups
    property string previousPopup: ""
    // content size of the page that is sliding out (kept so it doesn't get re-laid-out while the card resizes)
    property int prevPageW: 300
    property int prevPageH: 260
    // the page that is sliding out
    property int switchDirection: 1
    // 1 = new page enters from the right, -1 = from the left
    property real pageProgress: 1
    // 0 -> 1 while the pages slide
    property bool switchingPopup: false
    // true while the island is changing size; turns its size animations on
    property bool morphing: false
    // ── State that must outlive the popups ──────────────────────────
    // Control panel
    property bool caffeine: false
    property bool nightLight: false
    // Screenshot options
    property bool shotCopy: true
    property bool shotSave: true
    property bool shotEdit: false
    property bool shotCursor: false
    property int shotDelay: 0
    // Color picker: what a pick copies to the clipboard (hex | rgb | hsl)
    property string colorFormat: "hex"
    // Do Not Disturb, remembered in a file so it survives restarts
    property bool dnd: dndFile.text().trim() === "1"
    // ── Popup look (one place for every popup) ──────────────────────
    // Space between the card edge and the popup content
    readonly property int popupPadding: 16
    // Corner radius of the blocks sitting in the corners of the content
    readonly property int popupInnerRadius: 16
    // Concentric corners: outer radius = inner radius + padding
    readonly property int popupRadius: popupInnerRadius + popupPadding
    // ── Settings ────────────────────────────────────────────────────
    // Night light command. Needs a program that keeps running while it's active.
    // hyprsunset alternative: ["hyprsunset", "-t", "4000"]
    readonly property var nightLightCmd: ["gammastep", "-O", "4000"]
    // Re-apply the last wallpaper picked in the wallpaper popup when the shell starts.
    // Set to false if something else already sets your wallpaper at login.
    readonly property bool restoreWallpaper: true
    // Remember everything you copy (needs cliphist + wl-clipboard).
    // Set to false if you already run "wl-paste --watch cliphist store" yourself.
    readonly property bool watchClipboard: true
    // Close the open popup when you click anywhere outside it (Hyprland).
    // Also gives the popup a chance at keyboard input. Set to false to turn it off.
    readonly property bool closeOnOutsideClick: true
    // How many notifications to keep in the list (oldest are dropped first)
    readonly property int maxNotifications: 50
    // Popups that read shared state or close themselves get a reference to root
    readonly property var shellPopups: ["control-panel", "notifications", "screenshot", "clipboard", "color-picker"]
    // Notification list (the server below fills it)
    property alias notifFeed: feedModel
    readonly property int notifCount: feedModel.count
    property int updateCount: 0
    readonly property string updateScript: Quickshell.env("HOME") + "/.config/quickshell/scripts/update.sh"

    function toggleDnd() {
        dnd = !dnd;
        dndFile.setText(dnd ? "1" : "0");
        if (dnd)
            toasts.hide();

    }

    function lockScreen() {
        activePopup = "";
        lockscreen.lock();
    }

    // ── Popups ──────────────────────────────────────────────────────
    function togglePopup(actionId) {
        if (actionId === "wallpaper") {
            activePopup = "";
            wallpapers.toggle();
            return ;
        }
        activePopup = (activePopup === actionId) ? "" : actionId;
        if (actionId === "update") {
            activePopup = "";
            updater.running = true;
            return ;
        }
    }

    // position in the pill; decides which way pages slide
    function popupIndex(id) {
        const ids = ["calendar", "control-panel", "wallpaper", "notifications", "screenshot", "clipboard", "color-picker"];
        return ids.indexOf(id);
    }

    function popupSource(id) {
        switch (id) {
        case "calendar":
            return Qt.resolvedUrl("popups/CalendarPopup.qml");
        case "control-panel":
            return Qt.resolvedUrl("popups/ControlPanelPopup.qml");
        case "wallpaper":
            return Qt.resolvedUrl("popups/WallpaperPopup.qml");
        case "notifications":
            return Qt.resolvedUrl("popups/NotificationsPopup.qml");
        case "screenshot":
            return Qt.resolvedUrl("popups/ScreenshotPopup.qml");
        case "clipboard":
            return Qt.resolvedUrl("popups/ClipboardPopup.qml");
        case "color-picker":
            return Qt.resolvedUrl("popups/ColorPickerPopup.qml");
        default:
            return "";
        }
    }

    // ── Notifications ───────────────────────────────────────────────
    // The server lives here so it keeps receiving notifications while the popup is closed.
    // notifFeed holds one snapshot row per notification, newest first.
    // The live Notification object is looked up by id when you dismiss it or press an action.
    function notifById(nid) {
        const list = notifServer.trackedNotifications.values;
        for (let i = 0; i < list.length; i++) {
            if (list[i].id === nid)
                return list[i];

        }
        return null;
    }

    function feedRemove(nid) {
        for (let i = 0; i < feedModel.count; i++) {
            if (feedModel.get(i).nid === nid) {
                feedModel.remove(i);
                return ;
            }
        }
    }

    function dismissNotif(nid) {
        const n = notifById(nid);
        if (n)
            n.dismiss();

        feedRemove(nid);
    }

    function invokeNotif(nid, actionId) {
        const n = notifById(nid);
        if (!n)
            return ;

        for (let i = 0; i < n.actions.length; i++) {
            if (n.actions[i].identifier === actionId) {
                n.actions[i].invoke();
                return ;
            }
        }
    }

    function clearNotifications() {
        const list = notifServer.trackedNotifications.values.slice();
        for (let i = 0; i < list.length; i++) list[i].dismiss()
        feedModel.clear();
    }

    onActivePopupChanged: {
        // must be set before anything that changes the island's size
        morphing = true;
        morphTimer.restart();
        pageSlideAnim.stop();
        if (activePopup === "") {
            switchingPopup = false;
            previousPopup = "";
            popupVisible = false; // island shrinks back into the pill
            unloadTimer.restart(); // keep the page until it has finished
            return ;
        }
        unloadTimer.stop();
        if (popupVisible && shownPopup !== "" && shownPopup !== activePopup) {
            previousPopup = shownPopup;
            prevPageW = clockActionPill.pageW;
            prevPageH = clockActionPill.pageH;
            switchDirection = popupIndex(activePopup) >= popupIndex(shownPopup) ? 1 : -1;
            pageProgress = 0;
            switchingPopup = true;
            shownPopup = activePopup;
            pageSlideAnim.start();
        } else {
            previousPopup = "";
            switchingPopup = false;
            pageProgress = 1;
            shownPopup = activePopup;
            popupVisible = true;
        }
    }

    Process {
        id: updateCheck

        command: ["sh", root.updateScript, "count"]

        stdout: StdioCollector {
            onStreamFinished: root.updateCount = Number(this.text.trim()) || 0
        }

    }

    // check at startup, then every 30 minutes
    Timer {
        interval: 1.8e+06
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: updateCheck.running = true
    }

    Process {
        id: updater

        command: ["kitty", "--title", "System update", "sh", root.updateScript]
        onExited: updateCheck.running = true
    }

    FileView {
        id: dndFile

        path: Quickshell.env("HOME") + "/.cache/quickshell/dnd"
        blockLoading: true
        printErrors: false
    }

    Timer {
        id: morphTimer

        interval: 450
        onTriggered: root.morphing = false
    }

    Timer {
        id: unloadTimer

        interval: 340
        onTriggered: root.shownPopup = ""
    }

    NumberAnimation {
        id: pageSlideAnim

        target: root
        property: "pageProgress"
        from: 0
        to: 1
        duration: 420
        easing.type: Easing.OutCubic
        onFinished: {
            root.switchingPopup = false;
            root.previousPopup = "";
        }
    }

    // ── App launcher (SUPER + Space) ────────────────────────────────
    AppLauncher {
        id: launcher

        onOpening: root.activePopup = "" // close any open popup first
    }

    // ── Lock screen ─────────────────────────────────────────────────
    Lockscreen {
        id: lockscreen
    }

    // ── Volume / brightness OSD ─────────────────────────────────────
    Osd {
    }

    BatteryWatch {
    }

    ListModel {
        id: feedModel
    }

    Toasts {
        id: toasts

        shell: root
    }

    PowerMenu {
        onOpening: root.activePopup = ""
        onLockRequested: root.lockScreen()
    }

    Overview {
    }

    AltTab {
    }

    Cheatsheet {
    }

    WallpaperCarousel {
        id: wallpapers
    }

    NotificationServer {
        id: notifServer

        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: (n) => {
            n.tracked = true;
            const nid = n.id;
            const acts = [];
            for (let i = 0; i < n.actions.length; i++) acts.push({
                "id": n.actions[i].identifier,
                "text": n.actions[i].text
            })
            // a notification that replaces an older one moves back to the top
            root.feedRemove(nid);
            feedModel.insert(0, {
                "nid": nid,
                "time": Math.floor(Date.now() / 1000),
                "appName": n.appName || "",
                "appIcon": n.appIcon || "",
                "desktopEntry": n.desktopEntry || "",
                "summary": n.summary || "",
                "body": n.body || "",
                "image": n.image || "",
                "urgency": Number(n.urgency),
                "actions": JSON.stringify(acts)
            });
            // the app closed it, or it was dismissed elsewhere
            n.closed.connect(() => {
                toasts.remove(nid);
                return root.feedRemove(nid);
            });
            if (!n.lastGeneration && !lockscreen.locked && root.activePopup !== "notifications" && (!root.dnd || Number(n.urgency) === 2))
                toasts.show(Object.assign({
            }, feedModel.get(0)));

            while (feedModel.count > root.maxNotifications)root.dismissNotif(feedModel.get(feedModel.count - 1).nid)
        }
    }

    // ── Caffeine: stops the compositor from idling while on ─────────
    IdleInhibitor {
        window: mainBar
        enabled: root.caffeine
    }

    // ── Night light: runs the command while on ──────────────────────
    Process {
        id: nightLightProc

        command: root.nightLightCmd
        running: root.nightLight
        // command missing or crashed: flip the toggle back off
        onRunningChanged: {
            if (!running && root.nightLight)
                root.nightLight = false;

        }
    }

    // ── Wallpaper: restore the last chosen one on start ─────────────
    Process {
        id: wallpaperRestore

        command: ["sh", Quickshell.env("HOME") + "/.config/quickshell/scripts/set-wallpaper.sh", "--restore"]
        running: root.restoreWallpaper
    }

    // ── Clipboard history: store everything you copy ────────────────
    Process {
        command: ["wl-paste", "--type", "text", "--watch", "cliphist", "store"]
        running: root.watchClipboard
    }

    Process {
        command: ["wl-paste", "--type", "image", "--watch", "cliphist", "store"]
        running: root.watchClipboard
    }

    // ── Click outside to close; also lets a popup take keyboard input ──
    // ── Click outside to close; also lets a popup take keyboard input ──
    HyprlandFocusGrab {
        windows: [mainBar]
        active: root.popupVisible && root.closeOnOutsideClick && !lockscreen.locked
        onCleared: root.activePopup = ""
    }

    // ── The bar ─────────────────────────────────────────────────────
    PanelWindow {
        id: mainBar

        // tall enough for the biggest page; never resizes
        implicitHeight: 10 + 36 + 640 + root.popupPadding
        exclusiveZone: 46
        color: "transparent"
        WlrLayershell.keyboardFocus: root.popupVisible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "clock-action-pill"

        anchors {
            top: true
            left: true
            right: true
        }

        // ── Clock / actions pill ────────────────────────────────────
        Rectangle {
            id: clockActionPill

            property bool hovered: hoverHandler.hovered
            property bool expanded: hovered || root.activePopup !== ""
            readonly property int horizontalPadding: 36
            readonly property int collapsedWidth: Math.max(140, primaryGroup.implicitWidth + horizontalPadding)
            readonly property int expandedWidth: Math.max(collapsedWidth, actionRow.implicitWidth + horizontalPadding)
            // Font Awesome codepoints (Nerd Font). Swap for your own if you like.
            // The order here is also the order popups slide in (see popupIndex above).
            readonly property var actions: [{
                "name": "Calendar",
                "icon": "\uf073",
                "actionId": "calendar"
            }, {
                "name": "Control Panel",
                "icon": "\uf1de",
                "actionId": "control-panel"
            }, {
                "name": "Notification Center",
                "icon": "\uf0f3",
                "actionId": "notifications"
            }, {
                "name": "Screenshot",
                "icon": "\uf030",
                "actionId": "screenshot"
            }, {
                "name": "Clipboard",
                "icon": "\uf0ea",
                "actionId": "clipboard"
            }, {
                "name": "Update",
                "icon": "\uf021",
                "actionId": "update"
            }, {
                "name": "Color Picker",
                "icon": "\uf1fb",
                "actionId": "color-picker"
            }]
            // page size per popup
            readonly property int controlContentH: (root.shownPopup === "control-panel" && contentLoader.item) ? Math.min(640, Math.round(contentLoader.item.implicitHeight)) : 338
            readonly property int pageW: ({
                "calendar": 460,
                "control-panel": 600,
                "wallpaper": 560,
                "notifications": 380,
                "screenshot": 400,
                "clipboard": 380,
                "color-picker": 560
            })[root.shownPopup] || 300
            readonly property int pageH: ({
                "calendar": 250,
                "control-panel": controlContentH,
                "wallpaper": 456,
                "notifications": 440,
                "screenshot": 228,
                "clipboard": 460,
                "color-picker": 256
            })[root.shownPopup] || 260
            readonly property bool open: root.popupVisible

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 10
            width: open ? Math.max(expandedWidth, pageW + 2 * root.popupPadding) : (expanded ? expandedWidth : collapsedWidth)
            height: open ? 36 + pageH + root.popupPadding : 36
            radius: open ? root.popupRadius : 18
            color: Theme.glass
            border.color: root.activePopup !== "" ? Theme.accent60 : "#30ffffff"
            border.width: 1

            HoverHandler {
                id: hoverHandler
            }

            SystemClock {
                id: sysClock

                precision: SystemClock.Minutes
            }

            Row {
                id: mainRow

                // stays in the top strip while the island grows downward
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                height: 36
                spacing: 0

                // collapsed: clock
                Row {
                    id: primaryGroup

                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10
                    width: clockActionPill.expanded ? 0 : implicitWidth
                    opacity: clockActionPill.expanded ? 0 : 1
                    clip: true

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\uf017"
                        color: Theme.accent
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 16
                    }

                    Text {
                        id: clockText

                        anchors.verticalCenter: parent.verticalCenter
                        text: Qt.formatDateTime(sysClock.date, "HH:mm")
                        color: "#ffffff"
                        font.family: "JetBrains Mono"
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                    }

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 240
                            easing.type: Easing.OutCubic
                        }

                    }

                    Behavior on width {
                        NumberAnimation {
                            duration: 380
                            easing.type: Easing.OutCubic
                        }

                    }

                }

                // expanded: action icons
                Row {
                    id: actionRow

                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 25
                    width: clockActionPill.expanded ? implicitWidth : 0
                    opacity: clockActionPill.expanded ? 1 : 0
                    clip: true

                    Repeater {
                        model: clockActionPill.actions

                        delegate: Item {
                            id: actionItem

                            property bool isActive: root.activePopup === modelData.actionId

                            width: glyph.implicitWidth
                            height: 36 // full-height click target

                            Text {
                                id: glyph

                                anchors.centerIn: parent
                                text: modelData.icon
                                color: (actionItem.isActive || iconMouse.containsMouse) ? Theme.accent : "#ffffff"
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 15
                                scale: actionItem.isActive ? 1.15 : 1

                                Behavior on scale {
                                    NumberAnimation {
                                        duration: 220
                                        easing.type: Easing.OutCubic
                                    }

                                }

                            }

                            // dot on the bell while there are notifications
                            Rectangle {
                                readonly property bool on: (modelData.actionId === "notifications" && root.notifCount > 0) || (modelData.actionId === "update" && root.updateCount > 0)

                                anchors.right: glyph.right
                                anchors.top: glyph.top
                                anchors.rightMargin: -3
                                anchors.topMargin: -1
                                width: 7
                                height: 7
                                radius: 3.5
                                color: Theme.accent
                                border.width: 1
                                border.color: "#0e0e0e"
                                opacity: on ? 1 : 0
                                scale: on ? 1 : 0.2

                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 180
                                    }

                                }

                                Behavior on scale {
                                    NumberAnimation {
                                        duration: 300
                                        easing.type: Easing.OutCubic
                                    }

                                }

                            }

                            MouseArea {
                                id: iconMouse

                                anchors.fill: parent
                                anchors.leftMargin: -8
                                anchors.rightMargin: -8
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.togglePopup(modelData.actionId)
                            }

                        }

                    }

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 280
                            easing.type: Easing.OutCubic
                        }

                    }

                    Behavior on width {
                        NumberAnimation {
                            duration: 400
                            easing.type: Easing.OutCubic
                        }

                    }

                }

            }

            // ── The open page, inside the island itself ─────────────────
            Item {
                id: pageViewport

                property real contentOpacity: clockActionPill.open ? 1 : 0

                anchors.fill: parent
                anchors.topMargin: 36
                anchors.leftMargin: root.popupPadding
                anchors.rightMargin: root.popupPadding
                anchors.bottomMargin: Math.min(root.popupPadding, Math.max(0, parent.height - 36))
                clip: true

                Item {
                    id: pageHolder

                    // how far the pages travel sideways when you switch
                    readonly property real travel: width * 0.3

                    anchors.horizontalCenter: parent.horizontalCenter
                    width: clockActionPill.pageW
                    height: clockActionPill.pageH

                    // previous popup slides out and fades away
                    Loader {
                        id: previousPage

                        width: root.prevPageW
                        height: root.prevPageH
                        active: root.switchingPopup && root.previousPopup !== ""
                        source: root.popupSource(root.previousPopup)
                        x: (pageHolder.width - width) / 2 - (root.switchingPopup ? root.switchDirection * root.pageProgress * pageHolder.travel : 0)
                        opacity: pageViewport.contentOpacity * (root.switchingPopup ? Math.max(0, 1 - root.pageProgress * 1.8) : 0)
                        onLoaded: {
                            if (root.shellPopups.indexOf(root.previousPopup) >= 0)
                                item.shell = root;

                        }
                        onStatusChanged: {
                            if (status === Loader.Error)
                                console.error("Failed to load previous popup:", source);

                        }
                    }

                    // new popup slides in and fades up
                    Loader {
                        id: contentLoader

                        width: clockActionPill.pageW
                        height: clockActionPill.pageH
                        active: root.shownPopup !== ""
                        source: root.popupSource(root.shownPopup)
                        x: (pageHolder.width - width) / 2 + (root.switchingPopup ? root.switchDirection * (1 - root.pageProgress) * pageHolder.travel : 0)
                        opacity: pageViewport.contentOpacity * (root.switchingPopup ? Math.min(1, root.pageProgress * 1.8) : 1)
                        onLoaded: {
                            if (root.shellPopups.indexOf(root.shownPopup) >= 0)
                                item.shell = root;

                        }
                        onStatusChanged: {
                            if (status === Loader.Error)
                                console.error("Failed to load popup:", source);

                        }
                    }

                }

                Behavior on contentOpacity {
                    NumberAnimation {
                        duration: 220
                        easing.type: Easing.OutCubic
                    }

                }

            }

            Behavior on height {
                enabled: root.morphing

                NumberAnimation {
                    duration: root.popupVisible ? 420 : 340
                    easing.type: Easing.OutCubic
                }

            }

            Behavior on radius {
                NumberAnimation {
                    duration: 340
                    easing.type: Easing.OutCubic
                }

            }

            Behavior on width {
                enabled: root.morphing || !root.popupVisible

                NumberAnimation {
                    duration: 420
                    easing.type: Easing.OutCubic
                }

            }

        }

        // ── Workspace pill (left of the clock pill) ─────────────────
        Rectangle {
            id: islandPill

            readonly property bool active: island.mode !== "clock"

            // sits to the left of the clock pill and follows it when it expands
            anchors.right: clockActionPill.left
            anchors.rightMargin: 10
            anchors.top: clockActionPill.top
            width: active ? island.implicitWidth + 32 : 0
            visible: width > 1
            opacity: active ? 1 : 0
            height: 36
            radius: 18
            color: Theme.glass
            border.color: "#30ffffff"
            border.width: 1
            clip: true

            Island {
                id: island

                anchors.centerIn: parent
                width: implicitWidth
            }

            // click: stop a recording, otherwise play / pause
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: island.action()
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: 220
                }

            }

            Behavior on width {
                NumberAnimation {
                    duration: 420
                    easing.type: islandPill.active ? Easing.OutBack : Easing.OutCubic
                    easing.overshoot: 1.1
                }

            }

        }

        // clicks pass through everywhere except the two pills
        mask: Region {
            item: clockActionPill

            Region {
                item: islandPill
            }

        }

        // blur only what is behind the two pills, following their size and corners
        BackgroundEffect.blurRegion: Region {
            item: clockActionPill
            radius: clockActionPill.radius

            Region {
                item: islandPill
                radius: islandPill.radius
            }

        }

    }

}
