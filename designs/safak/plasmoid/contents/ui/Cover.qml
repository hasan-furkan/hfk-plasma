import QtQuick
import QtQuick.Effects
// Cover of the track; without one, a small dawn.
Item {
    id: c
    property url source
    property real radius: 10
    readonly property bool has: art.status === Image.Ready
    Rectangle { anchors.fill: parent; radius: c.radius; visible: !c.has
        gradient: Gradient { GradientStop { position: 0; color: "#22314e" } GradientStop { position: 0.45; color: "#75708a" } GradientStop { position: 0.72; color: "#d79a8f" } GradientStop { position: 1; color: "#f6cba6" } } }
    Image { id: art; anchors.fill: parent; source: c.source; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(c.width * 2, c.height * 2); visible: false }
    Rectangle { id: shape; anchors.fill: parent; radius: c.radius; visible: false; layer.enabled: true }
    MultiEffect { anchors.fill: parent; visible: c.has; source: art; maskEnabled: true; maskSource: shape; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
}
