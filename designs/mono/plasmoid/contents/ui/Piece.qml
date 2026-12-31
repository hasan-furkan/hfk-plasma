import QtQuick
// One solid piece of the dock. While its panel is open it turns light.
Item {
    id: p
    property string module: ""
    property var dock
    property string label
    property int pad: 14
    property real slack: 0      // keeps the width still while digits change; the content stays centred
    property alias spacing: row.spacing
    default property alias content: row.data
    readonly property bool open: module !== "" && dock.openModule === module
    readonly property color fg: open ? Style.ink : Style.text
    readonly property color quiet: open ? "#5b5e60" : Style.soft
    signal wheel(int steps)
    implicitWidth: Math.ceil(row.implicitWidth + pad * 2 + slack)
    width: implicitWidth; height: 52
    Accessible.role: module ? Accessible.Button : Accessible.Grouping
    Accessible.name: label
    Accessible.onPressAction: if (module) dock.toggle(module)
    Rectangle {
        anchors.fill: parent; radius: 16
        color: p.open ? Style.text : area.pressed && p.module ? Style.lifted : area.containsMouse && p.module ? Style.raised : Style.ground
        border.width: 1; border.color: p.open ? Style.text : Style.edge
        Behavior on color { ColorAnimation { duration: Style.fast } }
    }
    MouseArea {
        id: area
        anchors.fill: parent; hoverEnabled: true
        property int turned: 0
        cursorShape: p.module ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (p.module) p.dock.toggle(p.module)
        onWheel: w => { turned += w.angleDelta.y; const n = Math.trunc(turned / 120); if (n) { turned -= n * 120; p.wheel(n) } }
    }
    Row { id: row; x: Math.round((p.width - width) / 2); height: parent.height; spacing: 7 }
    Component.onCompleted: if (module) dock.register(module, p)
}
