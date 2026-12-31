import QtQuick
import QtQuick.Layouts
// One of several targets that share a piece.
Item {
    id: h
    property string module
    property string label
    property int side: 9
    property var dock
    default property alias content: r.data
    implicitWidth: r.implicitWidth + 2 * side
    Layout.preferredWidth: implicitWidth; Layout.preferredHeight: 46
    Accessible.role: Accessible.Button
    Accessible.name: label
    Rectangle {
        anchors.fill: parent; anchors.topMargin: 5; anchors.bottomMargin: 5; radius: 18
        color: Qt.rgba(1, 1, 1, h.dock.openModule === h.module ? 0.14 : m.pressed ? 0.05 : m.containsMouse ? 0.08 : 0)
        Behavior on color { ColorAnimation { duration: Style.fast } }
    }
    RowLayout { id: r; anchors.centerIn: parent; spacing: 11 }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: h.dock.toggle(h.module) }
    Component.onCompleted: dock.register(module, h)
}
