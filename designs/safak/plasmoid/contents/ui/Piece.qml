import QtQuick
// A dock piece. Children lie over the sky; a click asks the dock for the piece's panel.
Item {
    id: p
    property string module
    property string label: module
    property var dock
    property alias value: sky.value
    property alias strength: sky.strength
    property alias corners: sky.corners
    property int pad: 16
    property int padRight: pad
    default property alias content: box.data
    readonly property bool open: module !== "" && dock.openModule === module
    signal wheel(int steps)
    implicitWidth: box.childrenRect.width + pad + padRight
    width: Math.ceil(implicitWidth); height: 56
    Accessible.role: module ? Accessible.Button : Accessible.Grouping
    Accessible.name: label
    Accessible.onPressAction: if (module) dock.toggle(module)
    Sky { id: sky; anchors.fill: parent
        high: p.open ? "#2b3a56" : area.pressed && p.module ? "#141c2b" : area.containsMouse && p.module ? "#243149" : "#1a2436"
        low: p.open ? "#141c2c" : "#0d131f" }
    MouseArea {
        id: area
        property int turned: 0
        anchors.fill: parent; hoverEnabled: true
        cursorShape: p.module ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (p.module) p.dock.toggle(p.module)
        onWheel: w => { turned += w.angleDelta.y; const n = Math.trunc(turned / 120); if (n) { turned -= n * 120; p.wheel(n) } }
    }
    Item { id: box; x: p.pad; height: 56
        opacity: area.pressed && p.module ? 0.8 : 1 }
    Component.onCompleted: if (module) dock.register(module, p)
}
