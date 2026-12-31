import QtQuick
import QtQuick.Effects
// One floating lens of the dock. Its place on the screen follows from its group, so the glass knows what lies behind it.
Item {
    id: p
    property var dock
    property string module: ""
    default property alias content: inside.data
    readonly property bool open: module !== "" && dock.openModule === module
    signal wheel(int steps)
    height: 56
    Accessible.role: module ? Accessible.Button : Accessible.Grouping
    RectangularShadow { anchors.fill: parent; anchors.margins: 2; offset.y: 6; radius: 20; blur: 20; color: Qt.rgba(0, 0, 0, 0.42) }
    Lens { anchors.fill: parent; wall: p.dock.wall; originX: p.dock.screenX + p.parent.x + p.x; originY: p.dock.screenY + p.parent.y + p.y }
    Shade { anchors.fill: parent; radius: 20; open: p.open; hover: area.containsMouse && p.module !== ""; down: area.pressed && p.module !== "" }
    MouseArea {
        id: area
        anchors.fill: parent; hoverEnabled: true
        property int turned: 0
        cursorShape: p.module ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (p.module) p.dock.toggle(p.module)
        onWheel: w => { turned += w.angleDelta.y; const n = Math.trunc(turned / 120); if (n) { turned -= n * 120; p.wheel(n) } }
    }
    Item { id: inside; anchors.fill: parent }
    Component.onCompleted: if (module) dock.register(module, p)
}
