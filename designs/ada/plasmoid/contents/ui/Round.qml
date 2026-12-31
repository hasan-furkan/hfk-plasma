import QtQuick
// A round button with one pictogram.
Rectangle {
    id: r
    property string glyph
    property string label
    property bool strong: false
    signal clicked()
    implicitWidth: 40; implicitHeight: 40; radius: width / 2
    color: strong ? (m.containsMouse ? "#ffb858" : Style.accent) : m.containsMouse ? "#3a3b40" : "#003a3b40"
    scale: m.pressed ? 0.94 : 1
    Behavior on color { ColorAnimation { duration: Style.quick } }
    Behavior on scale { NumberAnimation { duration: Style.quick } }
    Accessible.role: Accessible.Button; Accessible.name: label
    Glyph { anchors.centerIn: parent; width: r.strong ? 24 : 20; height: width; name: r.glyph; color: r.strong ? Style.ink : Style.text }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: r.clicked() }
}
