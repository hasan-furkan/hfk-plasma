import QtQuick
Item {
    id: t
    required property var modelData
    property var d
    property var dock
    readonly property bool open: dock.menuOf === modelData.id
    property real pitch: 50
    readonly property bool active: !!modelData.active
    readonly property bool running: !!modelData.running
    width: pitch; height: 56
    Accessible.role: Accessible.Button
    Accessible.name: modelData.name
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter; y: 6
        width: Math.min(44, t.pitch - 2); height: 44; radius: 14
        color: Qt.rgba(1, 1, 1, t.active || t.open ? 0.13 : m.containsMouse ? 0.09 : 0)
        Behavior on color { ColorAnimation { duration: Style.fast } }
    }
    AppIcon {
        name: t.modelData.name; source: t.modelData.icon
        width: Math.min(30, t.pitch - 10); height: width
        anchors.horizontalCenter: parent.horizontalCenter; y: Math.round((56 - height) / 2) - 2
        opacity: t.running ? 1 : 0.62
        scale: m.pressed ? 0.90 : 1
        Behavior on scale { NumberAnimation { duration: Style.fast; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Style.fast } }
    }
    Row {   // running: a dot per window, up to three; active: the accent
        anchors.horizontalCenter: parent.horizontalCenter
        y: 45; spacing: 3; visible: t.running
        Repeater {
            model: t.active ? 1 : Math.max(1, Math.min(3, t.modelData.windows || 1))
            Rectangle { width: t.active ? 16 : 4; height: t.active ? 3 : 4; radius: height / 2; color: t.active ? Style.accent : Qt.rgba(1, 1, 1, 0.7) }
        }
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
