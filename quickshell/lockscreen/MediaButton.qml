import QtQuick

Rectangle {
    property string glyph: ""
    signal pressed()

    width: 36
    height: 36
    radius: 18
    color: area.containsMouse ? "#26ffffff" : "transparent"
    opacity: enabled ? 1 : 0.35

    Text {
        anchors.centerIn: parent
        text: parent.glyph
        color: "#ffffff"
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 14
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: parent.pressed()
    }
}
