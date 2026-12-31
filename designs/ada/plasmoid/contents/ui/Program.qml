import QtQuick
import org.kde.plasma.core as PlasmaCore
// One program: a disc behind the active one, a mark below the running ones.
Item {
    id: t
    required property var modelData
    property var d
    property var dock
    readonly property bool open: dock.menuOf === modelData.id
    property real pitch: 44
    readonly property bool active: !!modelData.active
    readonly property bool running: !!modelData.running
    width: pitch; height: Style.unit
    Accessible.role: Accessible.Button
    Accessible.name: modelData.name
    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 4; width: Math.min(36, t.pitch); height: 36; radius: width / 2
        color: t.active || t.open ? "#424348" : m.containsMouse ? "#34353a" : "#0034353a"
        Behavior on color { ColorAnimation { duration: Style.quick } } }
    AppIcon {
        anchors.horizontalCenter: parent.horizontalCenter; y: 22 - height / 2
        width: Math.min(26, t.pitch - 6); height: width
        source: t.modelData.icon; name: t.modelData.name
        opacity: t.running || m.containsMouse ? 1 : 0.62
        scale: m.pressed ? 0.9 : 1
        Behavior on scale { NumberAnimation { duration: Style.quick; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Style.quick } }
    }
    Rectangle { visible: t.running; anchors.horizontalCenter: parent.horizontalCenter; y: 42; height: 3; radius: 1.5
        width: t.active ? 14 : 3; color: t.active ? Style.accent : "#b4b4b7"
        Behavior on width { NumberAnimation { duration: Style.move; easing.type: Easing.OutCubic } } }
    PlasmaCore.ToolTipArea { anchors.fill: parent; active: t.dock.menuOf === ""; mainText: t.modelData.name; location: PlasmaCore.Types.BottomEdge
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
}
