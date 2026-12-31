import QtQuick
import QtQuick.Effects
// Album art with round corners; a note on clear glass when there is none.
Item {
    id: c
    property url source
    property real radius: 10
    Rectangle { anchors.fill: parent; radius: c.radius; visible: !art.ready; color: Qt.rgba(1, 1, 1, 0.14); border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.22)
        Symbol { anchors.centerIn: parent; width: Math.round(c.width * 0.5); height: width; name: "note" } }
    Image { id: art; readonly property bool ready: status === Image.Ready; anchors.fill: parent; source: c.source; visible: false; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(256, 256) }
    Rectangle { id: shape; anchors.fill: parent; radius: c.radius; visible: false; layer.enabled: art.ready }
    MultiEffect { anchors.fill: parent; visible: art.ready; source: art; maskEnabled: art.ready; maskSource: shape; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
}
