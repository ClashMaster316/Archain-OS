import QtQuick
import QtQuick.Effects

// Login screen. Type your password and press Enter.
// Click the name to switch user, click the session to change it.
Rectangle {
    id: page

    width: 1366
    height: 768
    color: "#0e0e0e"

    readonly property color accent: config.accent || "#8ab8ff"
    property int session: sessionModel.lastIndex
    property bool failed: false
    property bool busy: false
    property date now: new Date()
    property int picked: -1          // -1 = the user who logged in last

    readonly property string userName: {
        if (picked < 0 && userModel.lastUser)
            return userModel.lastUser;
        const u = users.count > 0 ? users.objectAt(Math.max(0, picked)) : null;
        return u ? u.title : "";
    }

    // user names, read from the model
    Instantiator {
        id: users
        model: userModel
        delegate: QtObject {
            required property string name
            property string title: name
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: page.now = new Date()
    }

    function login() {
        if (busy)
            return;
        busy = true;
        failed = false;
        sddm.login(userName, password.text, session);
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            page.busy = false;
            page.failed = true;
            password.text = "";
            password.forceActiveFocus();
        }
    }

    // session names, read from the model
    Instantiator {
        id: sessions
        model: sessionModel
        delegate: QtObject {
            required property string name
            property string title: name
        }
    }

    // The image is cropped to the screen first, then that result is blurred.
    // (Blurring the Image itself ignores the crop and zooms into a corner.)
    Item {
        anchors.fill: parent
        clip: true
        layer.enabled: true
        layer.effect: MultiEffect {
            autoPaddingEnabled: false
            blurEnabled: true
            blur: config.blur === undefined ? 0.25 : Number(config.blur)
            blurMax: 32
        }

        Image {
            anchors.fill: parent
            source: config.background || ""
            fillMode: Image.PreserveAspectCrop
        }

        // live wallpaper on top of the still image
        Loader {
            anchors.fill: parent
            active: !!config.video
            source: "Video.qml"
            onLoaded: item.source = Qt.resolvedUrl(config.video)
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#55000000"
    }

    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -40
        spacing: 14

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(page.now, "HH:mm")
            color: "#ffffff"
            font.family: "JetBrains Mono"
            font.pixelSize: Math.min(150, Math.round(page.height * 0.15))
            font.weight: Font.Black
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(page.now, "dddd, d MMMM")
            color: "#cccccc"
            font.family: "JetBrains Mono"
            font.pixelSize: 20
        }

        Item { width: 1; height: 24 }

        // just a label: click it to switch between users
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: page.userName
            textFormat: Text.PlainText
            color: "#ffffff"
            font.family: "JetBrains Mono"
            font.pixelSize: 16
            font.weight: Font.DemiBold

            MouseArea {
                anchors.fill: parent
                anchors.margins: -10
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (users.count > 1)
                        page.picked = (page.picked + 1) % users.count;
                    password.forceActiveFocus();
                }
            }
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 340
            height: 54
            radius: 27
            color: "#b30e0e0e"
            border.width: 1
            border.color: page.failed ? "#ff5c5c" : page.accent

            TextInput {
                id: password
                anchors.fill: parent
                anchors.leftMargin: 24
                anchors.rightMargin: 24
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                passwordCharacter: "●"
                clip: true
                color: "#ffffff"
                font.pixelSize: 16
                onAccepted: page.login()
                onTextChanged: if (text !== "") page.failed = false
            }

            Text {
                anchors.centerIn: parent
                visible: password.text === ""
                text: page.busy ? "Signing in…" : page.failed ? "Wrong password" : "Password"
                color: page.failed ? "#ff5c5c" : "#888888"
                font.family: "JetBrains Mono"
                font.pixelSize: 13
            }
        }
    }

    // session picker, bottom left
    Text {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 32
        text: sessions.count > 0 && sessions.objectAt(page.session) ? sessions.objectAt(page.session).title : ""
        color: "#cccccc"
        font.family: "JetBrains Mono"
        font.pixelSize: 13

        MouseArea {
            anchors.fill: parent
            anchors.margins: -12
            cursorShape: Qt.PointingHandCursor
            onClicked: page.session = (page.session + 1) % sessions.count
        }
    }

    // power buttons, bottom right
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 24
        spacing: 10

        Repeater {
            model: [
                { "icon": "\uf186", "run": () => sddm.suspend() },
                { "icon": "\uf021", "run": () => sddm.reboot() },
                { "icon": "\uf011", "run": () => sddm.powerOff() }
            ]

            delegate: Rectangle {
                required property var modelData

                width: 44
                height: 44
                radius: 14
                color: mouse.containsMouse ? "#26ffffff" : "#b30e0e0e"

                Text {
                    anchors.centerIn: parent
                    text: parent.modelData.icon
                    color: mouse.containsMouse ? page.accent : "#ffffff"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 16
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: parent.modelData.run()
                }
            }
        }
    }

    Component.onCompleted: password.forceActiveFocus()
}
