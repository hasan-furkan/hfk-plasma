import QtQuick
// One of several targets that share a piece; it turns light like a piece while its panel is open.
Item {
    id: t
    property string module
    property string label
    property string glyph
    property string figure              // a number beside the symbol
    property color color: Style.text
    property var dock
    readonly property bool open: dock.openModule === module
    width: row.implicitWidth + 16; height: 52
    Accessible.role: Accessible.Button; Accessible.name: label
    Accessible.onPressAction: dock.toggle(module)
    Rectangle { anchors.centerIn: parent; width: parent.width; height: 42; radius: 11
        color: t.open ? Style.text : m.pressed ? Style.lifted : m.containsMouse ? Style.raised : "transparent"
        Behavior on color { ColorAnimation { duration: Style.fast } } }
    Row { id: row; anchors.centerIn: parent; spacing: 4
        Glyph { width: 20; height: 20; name: t.glyph; color: t.open ? Style.ink : t.color }
        Fig { visible: t.figure !== ""; anchors.verticalCenter: parent.verticalCenter; size: 17; value: t.figure; color: t.open ? Style.accentOnLight : Style.accent } }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: t.dock.toggle(t.module) }
    Component.onCompleted: dock.register(module, t)
}
