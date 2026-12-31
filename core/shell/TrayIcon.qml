import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
// One background program in the dock: its icon and its clicks. Its menu opens through the Shell, like every other panel: onMenu: panels.toggle("tray", icon, it.id)
Item {
    id: i
    required property var look
    required property var data_                 // the Data
    required property string key                // id in data.tray.items
    property int size: 20
    property bool open: false                   // its menu is open
    readonly property var it: (data_.tray?.items ?? []).find(e => e.id === key) ?? null
    signal menu()
    implicitWidth: size + 10; implicitHeight: 38
    Accessible.role: Accessible.Button; Accessible.name: it?.title ?? ""
    Connections { target: i.data_.tray; function onWantsMenu(id) { if (id === i.key) i.menu() } }
    Rectangle { anchors.centerIn: parent; width: i.width; height: 32; radius: i.look.radius - 2; color: area.pressed || i.open ? i.look.press : area.containsMouse ? i.look.hover : "transparent"; Behavior on color { ColorAnimation { duration: i.look.fast } } }
    Image { id: own; anchors.centerIn: parent; width: i.size; height: i.size; source: i.it?.picture ?? ""; visible: status === Image.Ready; mipmap: true; fillMode: Image.PreserveAspectFit }
    Kirigami.Icon { anchors.centerIn: parent; width: i.size; height: i.size; visible: !own.visible; source: visible ? i.it?.icon ?? "" : ""; fallback: "application-x-executable"; Kirigami.Theme.inherit: false; Kirigami.Theme.textColor: i.look.text }
    Rectangle { visible: !!i.it?.attention; width: 8; height: 8; radius: 4; color: i.look.accent; border { width: 1.5; color: i.look.popup } x: i.width / 2 + i.size / 2 - 5; y: i.height / 2 - i.size / 2 - 2 }
    MouseArea {
        id: area
        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: e => {
            const at = i.mapToGlobal(i.width / 2, i.height / 2)
            if (e.button === Qt.RightButton) i.menu()
            else if (e.button === Qt.MiddleButton) i.data_.tray.middle(i.key, at.x, at.y)
            else if (!i.data_.tray.activate(i.key, at.x, at.y)) i.menu()
        }
        onWheel: w => { if (w.angleDelta.y) i.data_.tray.wheel(i.key, w.angleDelta.y, false); else if (w.angleDelta.x) i.data_.tray.wheel(i.key, w.angleDelta.x, true) }
    }
    PlasmaCore.ToolTipArea { anchors.fill: parent; z: -1; active: !i.open; mainText: i.it?.title ?? ""; subText: i.it?.note ?? ""; textFormat: Text.PlainText }
}
