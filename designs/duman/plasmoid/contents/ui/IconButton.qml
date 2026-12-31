import QtQuick
Item {
    id: b
    property string glyph
    property string label
    property real size: 36
    property real glyphSize: 20
    property bool filled: false
    property color tint: Style.accent
    signal clicked()
    implicitWidth: size; implicitHeight: size
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onSpacePressed: clicked()
    Rectangle {
        anchors.fill: parent; radius: width / 2
        color: b.filled ? (m.containsMouse ? Qt.lighter(b.tint, 1.08) : b.tint) : m.containsMouse ? Style.hover : "transparent"
        border.width: b.activeFocus ? 2 : 0; border.color: b.filled ? Style.text : b.tint
        scale: m.pressed ? 0.94 : 1
        Behavior on scale { NumberAnimation { duration: Style.fast } }
        Behavior on color { ColorAnimation { duration: Style.fast } }
    }
    Glyph { anchors.centerIn: parent; width: b.glyphSize; height: b.glyphSize; name: b.glyph; color: b.filled ? Style.ink : m.containsMouse ? Style.text : Style.soft }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}
