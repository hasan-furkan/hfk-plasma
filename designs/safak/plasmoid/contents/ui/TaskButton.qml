import QtQuick
Item {
    id: t
    required property var modelData
    property var d
    property var dock
    readonly property bool open: dock.menuOf === modelData.id
    property real pitch: 48
    readonly property bool active: !!modelData.active
    readonly property bool running: !!modelData.running
    width: pitch; height: 56
    Accessible.role: Accessible.Button
    Accessible.name: modelData.name
    Accessible.onPressAction: d.activateTask(modelData.id)
    Rectangle {   // the active program stands in its own light
        anchors.horizontalCenter: parent.horizontalCenter
        y: 6; width: Math.min(44, t.pitch - 2); height: 44; radius: 12
        opacity: t.active || t.open ? 1 : m.containsMouse ? 0.55 : 0
        Behavior on opacity { NumberAnimation { duration: Style.fast } }
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(0.78, 0.86, 1, 0.07) }
            GradientStop { position: 0.45; color: Qt.rgba(0.72, 0.68, 0.80, 0.11) }
            GradientStop { position: 1; color: t.active ? Qt.rgba(0.93, 0.66, 0.56, 0.52) : Qt.rgba(0.78, 0.86, 1, 0.16) }
        }
    }
    AppIcon {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 11; width: Math.min(30, t.pitch - 10); height: width
        name: t.modelData.name; source: t.modelData.icon
        scale: m.pressed ? 0.92 : 1
        Behavior on scale { NumberAnimation { duration: Style.fast; easing.type: Easing.OutCubic } }
    }
    Row {   // one point per window, up to three; a bar for the program in front
        anchors.horizontalCenter: parent.horizontalCenter
        y: 45; spacing: 3; visible: t.running
        Repeater { model: t.active ? 1 : Math.max(1, Math.min(3, t.modelData.windows || 1))
            Rectangle { width: t.active ? 16 : 4; height: 3; radius: 1.5; color: t.active ? "#ffe0c6" : "#94a3bf" } }
    }
    MouseArea {
        id: m
        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: e => {
            if (e.button === Qt.RightButton) t.dock.toggle("program", t, t.modelData)
            else if (e.button === Qt.MiddleButton) t.d.newWindow(t.modelData.id)
            else t.d.activateTask(t.modelData.id)
        }
    }
}
