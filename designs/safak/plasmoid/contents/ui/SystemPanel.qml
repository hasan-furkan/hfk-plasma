import QtQuick
// All of the system in one panel of fixed size: a piece of sky each for processor, graphics card and memory, the disk below as a low horizon. The part the hand rests on in the dock is lit.
Item {
    id: p
    property var d
    property string part
    readonly property int column: 262
    readonly property int tall: 484
    implicitWidth: columns.width + 24; implicitHeight: 12 + tall + 10 + 64 + 12
    component Card: Rectangle {
        property string part
        readonly property bool lit: p.part === part
        width: p.column; height: p.tall; radius: 17; color: Qt.rgba(0.80, 0.87, 1, lit ? 0.075 : 0.03)
        Behavior on color { ColorAnimation { duration: Style.fast } }
        Rectangle { z: 2; anchors.fill: parent; radius: 17; color: "transparent"; border.width: 1; border.color: parent.lit ? Style.alpha(Style.peach, 0.62) : Qt.rgba(0.78, 0.86, 1, 0.08)
            Behavior on border.color { ColorAnimation { duration: Style.fast } } }
    }
    Row {
        id: columns
        x: 12; y: 12; spacing: 10
        Card { part: "cpu"; CpuPanel { anchors.fill: parent; d: p.d } }
        Card { part: "gpu"; visible: p.d.hasGpu; GpuPanel { anchors.fill: parent; d: p.d } }
        Card { part: "memory"; MemoryPanel { anchors.fill: parent; d: p.d } }
    }
    Card { part: "disk"; x: 12; y: 12 + p.tall + 10; width: columns.width; height: 64; DiskPanel { anchors.fill: parent; d: p.d } }
}
