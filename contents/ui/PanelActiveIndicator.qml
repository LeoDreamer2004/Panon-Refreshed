import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

// Match the panel's expanded-applet indicator, but only for one section.
KSvg.FrameSvgItem {
    id: root
    property bool selected: false
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property var containerMargins: {
        let item = parent
        while (item) {
            if (item.isAppletContainer) return item.getMargins
            item = item.parent
        }
        return undefined
    }
    anchors {
        fill: parent
        bottomMargin: !root.vertical && root.containerMargins ? -root.containerMargins('bottom', true) : 0
        topMargin: !root.vertical && root.containerMargins ? -root.containerMargins('top', true) : 0
        leftMargin: root.vertical && root.containerMargins ? -root.containerMargins('left', true) : 0
        rightMargin: root.vertical && root.containerMargins ? -root.containerMargins('right', true) : 0
    }
    // This lives inside the compact content, unlike Plasma's outer indicator.
    // Keep its edge above content while using its full bounds as the popup anchor.
    z: 1
    imagePath: "widgets/tabbar"
    prefix: {
        let name = "south-active-tab"
        switch (Plasmoid.location) {
        case PlasmaCore.Types.LeftEdge: name = "west-active-tab"; break
        case PlasmaCore.Types.TopEdge: name = "north-active-tab"; break
        case PlasmaCore.Types.RightEdge: name = "east-active-tab"; break
        }
        return hasElementPrefix(name) ? name : "active-tab"
    }
    visible: opacity > 0
    opacity: selected ? 1 : 0
    Behavior on opacity {
        NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.InOutQuad }
    }
}
