import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "media"

Item {
    id: root
    property string mode: "media"
    property bool opened: false
    readonly property bool lyricsOpen: opened && mode === "lyrics"
    function prepareLyrics() {
        if (!lyricView.cached && lyricWindow.entries?.length) {
            lyricView.initialIndex = currentLyricIndex
            lyricView.cached = true
        }
    }
    property var lyricWindow: ({})
    property int currentLyricIndex: -1
    property string title: ""
    property string artist: ""
    property real position: 0
    property bool playing: false
    property bool canSeek: false
    property bool showTranslation: true
    property bool showFurigana: true
    property string lyricFont: ""
    signal seekRequested(real position)
    signal translationToggleRequested()
    signal furiganaToggleRequested()
    implicitWidth: mode === "media" ? 320 : 420
    implicitHeight: mode === "media" ? 300 : 360
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Layout.preferredWidth: implicitWidth
    Layout.preferredHeight: implicitHeight
    Layout.maximumWidth: implicitWidth
    Layout.maximumHeight: implicitHeight

    // Reuse KDE's media component, including its player selector and controls.
    MediaController {
        id: controller
        visible: false
        expanded: mediaView.visible && mediaView.status === Loader.Ready
    }
    Loader {
        id: mediaView
        objectName: "mediaView"
        width: 320
        height: 300
        visible: root.opened && root.mode === "media"
        asynchronous: !visible
        sourceComponent: controller.fullRepresentation
    }
    // Keep the list for repeat opens of the same track, not the next track.
    Loader {
        id: lyricView
        objectName: "lyricView"
        width: 420
        height: 360
        visible: root.lyricsOpen
        property bool cached: false
        property int initialIndex: -1
        active: root.lyricsOpen || cached
        asynchronous: !root.lyricsOpen
        onLoaded: cached = true
        sourceComponent: lyricContent
    }
    onLyricWindowChanged: if (!lyricsOpen) lyricView.cached = false
    onLyricsOpenChanged: if (!lyricsOpen) lyricView.initialIndex = currentLyricIndex
    Component {
        id: lyricContent
        ColumnLayout {
            spacing: 0
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                Layout.topMargin: Kirigami.Units.smallSpacing
                QQC2.Label {
                    text: root.title
                    Layout.fillWidth: true
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }
                QQC2.ToolButton {
                    text: "译"; checkable: true; checked: root.showTranslation
                    onClicked: root.translationToggleRequested()
                }
                QQC2.ToolButton {
                    text: "音"; checkable: true; checked: root.showFurigana
                    onClicked: root.furiganaToggleRequested()
                }
            }
            QQC2.Label {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                visible: root.artist.length > 0
                text: root.artist
                textFormat: Text.PlainText
                font.pixelSize: 13
                color: Kirigami.Theme.disabledTextColor
                elide: Text.ElideRight
            }
            DesktopLyrics {
                objectName: "popupLyrics"
                renderActive: root.lyricsOpen
                showHeader: false
                Layout.fillWidth: true
                Layout.fillHeight: true
                trackTitle: root.title
                trackArtist: root.artist
                lyricWindow: root.lyricWindow
                currentLyricIndex: root.lyricsOpen ? root.currentLyricIndex : lyricView.initialIndex
                onRenderActiveChanged: if (renderActive) Qt.callLater(followPlayback)
                mediaPosition: root.position
                mediaPlaying: root.playing
                canSeek: root.canSeek
                lyricsAvailable: Boolean(root.lyricWindow.entries && root.lyricWindow.entries.length)
                preferredFont: root.lyricFont
                showTranslation: root.showTranslation
                showFurigana: root.showFurigana
                onSeekRequested: function(position) { root.seekRequested(position) }
            }
        }
    }
}
