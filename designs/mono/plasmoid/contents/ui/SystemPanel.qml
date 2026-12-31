import QtQuick
// All of the system in one panel of fixed size: a block each for processor, graphics card and memory, the disk below. The part the hand rests on in the dock is raised.
Item {
    id: p
    property var d
    property string part
    readonly property int tall: 426
    implicitWidth: columns.width + 20; implicitHeight: 10 + tall + 8 + 84 + 10
    component Card: Rectangle {
        property string part
        width: 280; height: p.tall; radius: 20; color: p.part === part ? Style.raised : "transparent"; border.width: 1; border.color: p.part === part ? Style.lifted : Style.edge
        Behavior on color { ColorAnimation { duration: Style.fast } }
    }
    Row {
        id: columns
        x: 10; y: 10; spacing: 8
        Card { part: "cpu"; CpuPanel { d: p.d } }
        Card { part: "gpu"; visible: p.d.hasGpu; GpuPanel { d: p.d } }
        Card { part: "memory"; MemoryPanel { d: p.d } }
    }
    Card { part: "disk"; x: 10; y: 10 + p.tall + 8; width: columns.width; height: 84; DiskPanel { anchors.fill: parent; d: p.d } }
}
