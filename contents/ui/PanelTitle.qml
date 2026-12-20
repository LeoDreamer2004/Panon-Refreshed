import QtQuick
import QtQuick.Window
import QtQuick.Controls as QQC2

Item {
    id: root
    property string text: ""
    property bool scrollActive: true
    readonly property real overflow: Math.max(0, label.implicitWidth - width)
    implicitWidth: Math.min(Math.ceil(label.implicitWidth), 180)
    implicitHeight: label.implicitHeight
    clip: true

    function resetScroll() {
        scroll.stop()
        label.x = 0
        if (overflow > 0 && visible) scroll.start()
    }
    onTextChanged: Qt.callLater(resetScroll)
    onOverflowChanged: Qt.callLater(resetScroll)
    onVisibleChanged: Qt.callLater(resetScroll)
    Component.onCompleted: Qt.callLater(resetScroll)

    QQC2.Label {
        id: label
        objectName: "panelTitleLabel"
        height: root.height
        text: root.text
        textFormat: Text.PlainText
        wrapMode: Text.NoWrap
        verticalAlignment: Text.AlignVCenter
    }
    SequentialAnimation {
        id: scroll
        loops: Animation.Infinite
        paused: running && (!root.scrollActive || (root.Window.window && !root.Window.window.visible))
        PauseAnimation { duration: 1000 }
        NumberAnimation {
            target: label; property: "x"
            from: 0; to: -root.overflow
            duration: Math.max(1200, root.overflow / 30 * 1000)
            easing.type: Easing.Linear
        }
        PauseAnimation { duration: 1200 }
        NumberAnimation {
            target: label; property: "x"
            from: -root.overflow; to: 0
            duration: Math.max(1200, root.overflow / 30 * 1000)
            easing.type: Easing.Linear
        }
    }
}
