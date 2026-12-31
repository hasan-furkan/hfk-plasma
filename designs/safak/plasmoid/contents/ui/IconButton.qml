import QtQuick
Item {
    id: b
    property string name
    property string label
    property real glyph: 20
    property bool strong: false
    signal clicked
    width: 40; height: 40
    activeFocusOnTab: true
    Accessible.role: Accessible.Button; Accessible.name: label
    Accessible.onPressAction: clicked()
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()
    Rectangle { anchors.fill: parent; radius: width * 0.36
        color: b.strong ? (m.containsMouse ? "#fbd3b2" : Style.peach) : Qt.rgba(0.78, 0.86, 1, m.containsMouse ? 0.13 : 0)
        border.width: b.activeFocus ? 2 : 0; border.color: b.strong ? "#fff3e8" : Style.rose
        scale: m.pressed ? 0.94 : 1
        Behavior on scale { NumberAnimation { duration: Style.fast } }
        Behavior on color { ColorAnimation { duration: Style.fast } } }
    Glyph { anchors.centerIn: parent; width: b.glyph; height: b.glyph; name: b.name; color: b.strong ? Style.ink : Style.text }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}
