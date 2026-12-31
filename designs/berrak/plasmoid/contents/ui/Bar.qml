import QtQuick
Rectangle {
    id: b
    property real level: NaN
    implicitHeight: 6; radius: height / 2; color: Qt.rgba(1, 1, 1, 0.14)
    Rectangle { height: parent.height; radius: parent.radius; color: Style.known(b.level) && b.level >= 90 ? Style.alarm : Style.text
        width: Style.known(b.level) ? Math.max(b.level > 0 ? height : 0, parent.width * Math.max(0, Math.min(100, b.level)) / 100) : 0 }
}
