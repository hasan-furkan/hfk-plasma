import QtQuick
// Round button with one symbol.
Rectangle {
    id: b
    property string glyph
    property string label
    property bool strong: false
    property bool mirrored: false
    property real symbol: Math.round(width * 0.46)
    signal clicked()
    width: 44; height: width; radius: width / 2
    color: strong ? (m.containsMouse ? "#ffffff" : Style.text) : m.containsMouse ? Style.lifted : Style.raised
    border.width: activeFocus ? 2 : 0; border.color: Style.accent
    scale: m.pressed ? 0.94 : 1
    activeFocusOnTab: true
    Accessible.role: Accessible.Button; Accessible.name: label
    Accessible.onPressAction: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onSpacePressed: clicked()
    Behavior on color { ColorAnimation { duration: Style.fast } }
    Behavior on scale { NumberAnimation { duration: Style.fast } }
    Glyph { anchors.centerIn: parent; width: b.symbol; height: width; name: b.glyph; color: b.strong ? Style.ink : Style.text; rotation: b.mirrored ? 180 : 0 }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}
