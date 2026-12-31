import QtQuick
import QtQuick.Effects
import "core/shell" as Shell
// The popup of one module: the same lens as the dock, only larger. The middle is frosted from the wallpaper and covers what lies behind; the edge stays clear.
// (The compositor's blur is not used: it would also paint a strip behind the dock.)
Shell.Popup {
    id: w
    property var dock
    property Component body
    readonly property int reach: 48
    readonly property real originX: dock.screenX + (visualParent?.x ?? 0)
    ground: Item {
        id: glass
        readonly property real originY: w.dock.screenY - w.gap - height
        Item {
            id: behind
            anchors.fill: parent; anchors.margins: -w.reach
            clip: true; visible: false; layer.enabled: true
            Rectangle { anchors.fill: parent; color: "#151b22" }
            Image { x: w.reach - w.originX; y: w.reach - glass.originY; width: w.dock.wall.screenW; height: w.dock.wall.screenH
                source: w.dock.wall.source; sourceSize.width: 480; fillMode: Image.PreserveAspectCrop; asynchronous: false }
            Rectangle { anchors.fill: parent
                gradient: Gradient { GradientStop { position: 0; color: "#a5101820" } GradientStop { position: 1; color: "#ad0b1118" } } }
        }
        Item {
            id: shape
            anchors.fill: behind; visible: false; layer.enabled: true
            Rectangle { anchors.fill: parent; anchors.margins: w.reach; radius: 28 }
        }
        MultiEffect { anchors.fill: behind; source: behind; autoPaddingEnabled: false; blurEnabled: true; blur: 1; blurMax: 40; maskEnabled: true; maskSource: shape; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
        Rectangle { anchors.fill: parent; radius: 28; color: Qt.rgba(1, 1, 1, 0.045) }
    }
    content: FocusScope {
        id: front; focus: true
        implicitWidth: inner.implicitWidth; implicitHeight: inner.implicitHeight
        width: implicitWidth; height: implicitHeight
        Loader {
            id: inner
            focus: true
            sourceComponent: w.body
            opacity: 0; y: 8
            Component.onCompleted: { opacity = 1; y = 0 }
            Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: Style.slow; easing.type: Easing.OutCubic } }
        }
        // over the content, so that a graph runs in under the edge
        Lens { anchors.fill: parent; wall: w.dock.wall; originX: w.originX; originY: w.dock.screenY - w.gap - height; radius: 28; bevel: 13; depth: 24; rimOnly: true }
    }
}
