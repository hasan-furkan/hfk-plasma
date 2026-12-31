import QtQuick
Item {
    id: t
    required property var modelData
    property var d
    property var dock
    readonly property bool open: dock.menuOf === modelData.id
    property real pitch: 46
    readonly property bool active: !!modelData.active
    readonly property bool running: !!modelData.running
    width: pitch; height: 52
    Accessible.role: Accessible.Button
    Accessible.name: modelData.name
    Rectangle {
        anchors.centerIn: parent; width: Math.min(42, t.pitch - 2); height: 42; radius: 11
        color: m.pressed || t.open ? Style.lifted : t.active || m.containsMouse ? Style.raised : "transparent"
        Behavior on color { ColorAnimation { duration: Style.fast } }
    }
    AppIcon {
        name: t.modelData.name; source: t.modelData.icon
        anchors.horizontalCenter: parent.horizontalCenter; y: 10
        width: Math.min(28, t.pitch - 8); height: width
        opacity: t.running || m.containsMouse ? 1 : 0.55     // not running: only waiting
        scale: m.pressed ? 0.92 : 1
        Behavior on opacity { NumberAnimation { duration: Style.fast } }
        Behavior on scale { NumberAnimation { duration: Style.fast } }
    }
    Rectangle {
        visible: t.running
        anchors.horizontalCenter: parent.horizontalCenter; y: 42
        width: t.active ? 16 : 4; height: 3; radius: 1.5
        color: t.active ? Style.accent : Style.soft
    }
    MouseArea {
        id: m
        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: e => {
            if (e.button === Qt.LeftButton) t.d.activateTask(t.modelData.id)
            else if (e.button === Qt.MiddleButton) t.d.newWindow(t.modelData.id)
            else t.dock.toggle("program", t, t.modelData)
        }
    }
}
