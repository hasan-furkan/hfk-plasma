import QtQuick
import QtQuick.Layouts
// A dock piece. Children go into a row; a click asks the dock to open its panel.
Item {
    id: p
    property string module: ""
    property color tint: "white"
    property real strength: 0.10
    property var dock
    property bool plate: true                   // on the common ground the piece itself shows hover, press and open panel
    readonly property real share: dock.share    // 0 = a piece of glass, 1 = a flat tile, see Ground.qml
    property int padLeft: 15
    property int padRight: 17
    property alias spacing: row.spacing
    default property alias content: row.data
    readonly property bool open: module !== "" && dock.openModule === module
    signal wheel(int steps)
    implicitWidth: row.implicitWidth + padLeft + padRight
    width: implicitWidth
    height: 46
    Accessible.role: Accessible.Button
    Accessible.name: module
    Glass { anchors.fill: parent; share: p.share; tint: p.tint; strength: p.strength; open: p.open; lit: area.containsMouse && p.module !== ""; pressed: area.pressed && p.module !== "" }
    Rectangle {      // the group's tile on the common ground
        visible: p.share > 0; opacity: p.share
        anchors.fill: parent; radius: 14
        color: Qt.tint(p.dock.tile, Qt.rgba(1, 1, 1, !p.plate || p.module === "" ? 0 : p.open ? 0.10 : area.pressed ? 0.02 : area.containsMouse ? 0.05 : 0))
        Behavior on color { ColorAnimation { duration: Style.fast } }
    }
    MouseArea {
        id: area
        anchors.fill: parent; hoverEnabled: true
        property int acc: 0
        cursorShape: p.module !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (p.module !== "") p.dock.toggle(p.module, p)
        onWheel: w => { acc += w.angleDelta.y; const n = Math.trunc(acc / 120); if (n) { acc -= n * 120; p.wheel(n) } }
    }
    RowLayout { id: row; x: p.padLeft; height: parent.height; spacing: 9 }
    Component.onCompleted: if (module !== "") dock.register(module, p)
    Component.onDestruction: if (module !== "" && dock) dock.register(module, null)
}
