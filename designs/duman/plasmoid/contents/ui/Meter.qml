import QtQuick
Rectangle {
    id: m
    property real value: 0
    property color tint: Style.accent
    property bool held: false            // follows the hand without a delay
    implicitHeight: 6; radius: height / 2
    color: Qt.rgba(1, 1, 1, 0.11)
    Rectangle {
        height: parent.height; radius: parent.radius; color: m.tint
        width: Style.known(m.value) && m.value > 0 ? Math.max(height, parent.width * Math.min(100, m.value) / 100) : 0
        Behavior on width { enabled: !m.held; NumberAnimation { duration: Style.slow; easing.type: Easing.OutCubic } }
    }
}
