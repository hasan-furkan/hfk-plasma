import QtQuick
import QtQuick.Effects
// Album art; without one, a drawn record.
Item {
    id: c
    property url source
    property real radius: 12
    readonly property bool ready: img.status === Image.Ready
    Rectangle {
        anchors.fill: parent; radius: c.radius; visible: !c.ready
        gradient: Gradient { GradientStop { position: 0; color: "#6b4a45" } GradientStop { position: 1; color: "#33292a" } }
        Rectangle {
            anchors.centerIn: parent; width: parent.width * 0.74; height: width; radius: width / 2; color: "#17181a"
            Repeater { model: c.width > 60 ? 3 : 1
                Rectangle { required property int index; anchors.centerIn: parent; width: parent.width * (0.86 - index * 0.16); height: width; radius: width / 2; color: "transparent"; border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.08) } }
            Rectangle { anchors.centerIn: parent; width: parent.width * 0.36; height: width; radius: width / 2; color: Style.music
                Rectangle { anchors.centerIn: parent; width: Math.max(2, parent.width * 0.2); height: width; radius: width / 2; color: "#17181a" } }
        }
    }
    Image { id: img; anchors.fill: parent; source: c.source; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: 400; visible: false }
    Rectangle { id: mask; anchors.fill: parent; radius: c.radius; layer.enabled: true; visible: false }
    MultiEffect { anchors.fill: parent; source: img; visible: c.ready; maskEnabled: true; maskSource: mask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
}
