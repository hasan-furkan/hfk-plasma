import QtQuick
Rectangle {
    id: b
    property string symbol
    property string hint
    property real glyph: 20
    property bool filled: false
    signal clicked()
    width: 40; height: 40; radius: height / 2
    color: filled ? (m.containsMouse ? "#ffffff" : Style.text) : Qt.rgba(1, 1, 1, m.containsMouse ? 0.14 : 0)
    scale: m.pressed ? 0.93 : 1
    activeFocusOnTab: true
    border.width: activeFocus ? 2 : 0; border.color: Style.accent
    Accessible.role: Accessible.Button
    Accessible.name: hint
    Behavior on color { ColorAnimation { duration: Style.fast } }
    Behavior on scale { NumberAnimation { duration: Style.fast } }
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()
    Symbol { anchors.centerIn: parent; width: b.glyph; height: b.glyph; name: b.symbol; color: b.filled ? Style.ink : Style.text }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}
