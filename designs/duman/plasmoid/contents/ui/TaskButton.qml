import QtQuick
import QtQuick.Layouts
Item {
    id: t
    property var modelData: ({})
    property var d
    property var dock
    readonly property bool open: dock.menuOf === modelData.id
    property real pitch: 46
    readonly property bool active: !!modelData.active
    readonly property bool running: !!modelData.running
    implicitWidth: pitch; implicitHeight: 46
    Layout.preferredWidth: pitch; Layout.preferredHeight: 46
    Accessible.role: Accessible.Button
    Accessible.name: modelData.name
    Rectangle {
        anchors.centerIn: parent
        width: Math.min(40, t.pitch - 2); height: 38; radius: 13
        color: Qt.rgba(1, 1, 1, t.active || t.open ? 0.13 : m.containsMouse ? 0.08 : 0)
        border.width: 1; border.color: Qt.rgba(1, 1, 1, t.active ? 0.10 : 0)
        Behavior on color { ColorAnimation { duration: Style.fast } }
    }
    AppIcon { name: t.modelData.name
        anchors.horizontalCenter: parent.horizontalCenter
        y: 8
        width: Math.min(28, t.pitch - 8); height: width
        source: t.modelData.icon || ""

        scale: m.pressed ? 0.90 : m.containsMouse ? 1.07 : 1
        Behavior on scale { NumberAnimation { duration: Style.fast; easing.type: Easing.OutCubic } }
    }
    Row {   // running: a dot per window (up to three); active: a bar
        anchors.horizontalCenter: parent.horizontalCenter
        y: 38; spacing: 3
        visible: t.running
        Repeater {
            model: t.active ? 1 : Math.max(1, Math.min(3, t.modelData.windows || 1))
            Rectangle { width: t.active ? 14 : 3; height: 3; radius: 1.5; color: t.active ? Style.accent : "#a9acae" }
        }
    }
    MouseArea {
        id: m
        anchors.fill: parent; hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: e => {
            if (e.button === Qt.LeftButton) t.d.activateTask(t.modelData.id)
            else if (e.button === Qt.MiddleButton) t.d.newWindow(t.modelData.id)
            else t.dock.toggle("program", t, t.modelData)
        }
    }
}
