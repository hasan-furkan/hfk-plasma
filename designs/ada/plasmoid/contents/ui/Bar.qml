import QtQuick
Rectangle {
    id: b
    property real value: NaN
    property color fill: value >= 90 ? Style.alarm : Style.accent
    implicitHeight: 10; radius: height / 2; color: Style.track
    Rectangle { visible: Style.known(b.value) && b.value > 0; height: parent.height; radius: height / 2; color: b.fill
        width: Math.max(height, Math.round(b.width * Math.min(100, b.value || 0) / 100)) }
}
