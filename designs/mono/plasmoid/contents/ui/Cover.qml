import QtQuick
import QtQuick.Effects
// The cover; without a picture, a tile with the first letter of the title.
Item {
    id: c
    property url source
    property string title
    property real radius: 12
    property color tile: Style.raised
    property color ink: Style.text
    readonly property bool shown: art.status === Image.Ready
    Rectangle {
        anchors.fill: parent; radius: c.radius; color: c.tile; visible: !c.shown
        Fig { anchors.centerIn: parent; size: Math.round(c.width * 0.56); value: (c.title || "M").charAt(0).toUpperCase(); color: c.ink }
    }
    Image { id: art; anchors.fill: parent; source: c.source; asynchronous: true; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(c.width * 2, c.height * 2); visible: false }
    Rectangle { id: mask; anchors.fill: parent; radius: c.radius; visible: false; layer.enabled: true }
    MultiEffect { anchors.fill: parent; source: art; visible: c.shown; maskEnabled: true; maskSource: mask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
}
