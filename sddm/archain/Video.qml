import QtQuick
import QtMultimedia

// Looping, silent background video. Kept in its own file so the login screen
// still works (with the still image) if Qt Multimedia is missing.
Item {
    id: root

    property url source
    readonly property bool playing: player.playbackState === MediaPlayer.PlayingState
                                    && player.position > 0

    MediaPlayer {
        id: player
        source: root.source
        videoOutput: output
        loops: MediaPlayer.Infinite
        // no audioOutput, so there is no sound
        onSourceChanged: play()
        Component.onCompleted: play()
    }

    VideoOutput {
        id: output
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
    }
}
