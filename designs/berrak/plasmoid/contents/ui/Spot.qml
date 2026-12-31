import QtQuick
// One of several targets inside the same lens.
Item {
    id: s
    property string module
    property string label
    property string symbol
    property color color: Style.text
    property var dock
    default property alias content: sign.data
    width: 38; height: 56
    Accessible.role: Accessible.Button; Accessible.name: label
    Shade { x: 1; width: parent.width - 2; y: 9; height: 38; radius: 13; open: s.dock.openModule === s.module; hover: m.containsMouse; down: m.pressed }
    Symbol { id: sign; anchors.centerIn: parent; width: 22; height: 22; name: s.symbol; color: s.color }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: s.dock.toggle(s.module) }
    Component.onCompleted: dock.register(module, s)
}
