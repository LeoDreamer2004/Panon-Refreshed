import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

Item {
    id: root

    readonly property var cfg: plasmoid.configuration
    property var spectrum: []
    property real audioLevel: 0.0
    property string backendError: ""
    property string trackTitle: ""
    property string trackArtist: ""
    property string currentLyric: ""
    property var lyricTiming: ({})
    property var lyricWords: []
    property string lyricKey: ""
    property bool mediaPlaying: false
    property bool lyricsAvailable: false
    property bool audioAvailable: false
    property string artUrl: ""
    property bool mediaActive: false
    property bool popupOpen: false
    property string popupMode: "media"
    signal mediaRequested(var anchor)
    signal lyricsRequested(var anchor)
    signal lyricsHovered()
    signal controlRequested(string action)

    readonly property bool collapsed: !mediaActive && !audioAvailable && backendError.length === 0
    readonly property bool showLyrics: mediaActive && lyricsAvailable
    readonly property real spectrumWidth: cfg.panelSpectrumWidth
    readonly property real coverSize: Math.min(32, height)
    readonly property real mediaSectionWidth: coverSize + titleTicker.implicitWidth + Kirigami.Units.smallSpacing
    readonly property real contentWidth: (showLyrics ? cfg.preferredWidth : spectrumWidth)
                                        + (mediaActive ? mediaSectionWidth + 3 * Kirigami.Units.smallSpacing : 0)
    property real animatedWidth: collapsed ? 0 : contentWidth

    implicitWidth: animatedWidth
    implicitHeight: Kirigami.Units.gridUnit * 2
    Layout.minimumWidth: 0
    Layout.preferredWidth: animatedWidth
    Layout.maximumWidth: animatedWidth

    opacity: collapsed ? 0.0 : 1.0
    clip: !popupOpen

    Behavior on animatedWidth {
        NumberAnimation {
            duration: cfg.animateAutoHiding ? 250 : 0
            easing.type: Easing.InOutCubic
        }
    }
    Behavior on opacity {
        NumberAnimation { duration: cfg.animateAutoHiding ? 250 : 0 }
    }

    onAudioLevelChanged: {
        if (audioLevel > 0.0008) {
            silenceTimer.stop()
            audioAvailable = true
        } else if (audioAvailable && !silenceTimer.running) {
            silenceTimer.start()
        }
    }

    Timer {
        id: silenceTimer
        interval: 1500
        repeat: false
        onTriggered: root.audioAvailable = false
    }

    RowLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        Item {
            id: mediaSection
            visible: root.mediaActive
            Layout.minimumWidth: root.mediaSectionWidth
            Layout.preferredWidth: root.mediaSectionWidth
            Layout.maximumWidth: root.mediaSectionWidth
            Layout.fillHeight: true
            RowLayout {
                anchors.fill: parent
                spacing: Kirigami.Units.smallSpacing
                Image {
                    Layout.preferredWidth: root.coverSize
                    Layout.preferredHeight: width
                    source: root.artUrl
                    sourceSize: Qt.size(64, 64)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
                PanelTitle {
                    id: titleTicker
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    text: root.trackTitle
                    scrollActive: root.mediaPlaying
                    opacity: root.mediaPlaying ? 1 : 0.75
                }
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.BackButton | Qt.ForwardButton
                property int wheelDelta: 0
                onClicked: function(mouse) {
                    if (mouse.button === Qt.MiddleButton) root.controlRequested("playPause")
                    else if (mouse.button === Qt.BackButton) root.controlRequested("previous")
                    else if (mouse.button === Qt.ForwardButton) root.controlRequested("next")
                    // Include the panel padding so the popup cannot cover the indicator.
                    else root.mediaRequested(mediaIndicator)
                }
                onWheel: function(wheel) {
                    wheelDelta += (wheel.inverted ? -1 : 1) * (wheel.angleDelta.y || -wheel.angleDelta.x)
                    while (Math.abs(wheelDelta) >= 120) {
                        root.controlRequested(wheelDelta > 0 ? "volumeUp" : "volumeDown")
                        wheelDelta += wheelDelta > 0 ? -120 : 120
                    }
                }
            }
            PanelActiveIndicator {
                id: mediaIndicator
                selected: root.popupOpen && root.popupMode === "media"
            }
        }

        Item {
            visible: root.mediaActive
            Layout.preferredWidth: Kirigami.Units.smallSpacing
        }

        Spectrum {
            spectrum: root.spectrum
            audioLevel: root.audioLevel
            backendError: root.backendError
            preferredExtentOverride: root.spectrumWidth
            Layout.preferredWidth: root.spectrumWidth
            Layout.maximumWidth: root.spectrumWidth
            Layout.fillHeight: true
        }

        Rectangle {
            visible: root.showLyrics
            Layout.preferredWidth: 1
            Layout.preferredHeight: parent.height * 0.58
            color: Kirigami.Theme.textColor
            opacity: 0.22
        }

        Item {
            id: lyricsSection
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: root.showLyrics
            LyricTicker {
                anchors.fill: parent
                text: root.currentLyric
                timing: root.lyricTiming
                words: root.lyricWords
                lineKey: root.lyricKey
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                onEntered: root.lyricsHovered()
                onClicked: root.lyricsRequested(lyricsIndicator)
            }
            PanelActiveIndicator {
                id: lyricsIndicator
                selected: root.popupOpen && root.popupMode === "lyrics"
            }
        }
    }
}
