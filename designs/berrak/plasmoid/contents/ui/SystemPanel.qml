import QtQuick
import "core/i18n.js" as Lang
// All of the system behind one glass of fixed size: processor, graphics card and memory side by side, the disk below. The part the hand rests on in the dock is brighter.
Item {
    id: p
    property var d
    property string part
    readonly property int tall: 474
    implicitWidth: columns.width + 28; implicitHeight: 14 + tall + 8 + 64 + 14
    component Card: Rectangle {
        property string part
        readonly property bool lit: p.part === part
        width: 280; height: p.tall; radius: 18; color: Qt.rgba(1, 1, 1, lit ? 0.055 : 0.03); border.width: 1; border.color: lit ? Style.alpha(Style.accent, 0.7) : Qt.rgba(1, 1, 1, 0.07)
        Behavior on color { ColorAnimation { duration: Style.fast } }
        Behavior on border.color { ColorAnimation { duration: Style.fast } }
    }
    Row {
        id: columns
        x: 14; y: 14; spacing: 8
        Card { part: "cpu"; LoadPanel { side: 20; inner: 240; focus: false; title: Lang.t("CPU"); value: p.d.cpu; temp: p.d.cpuTemp; history: p.d.cpuHistory; entries: p.d.topCpu || [] } }
        Card { part: "gpu"; visible: p.d.hasGpu; GpuPanel { side: 20; inner: 240; focus: false; d: p.d } }
        Card { part: "memory"; MemoryPanel { side: 20; inner: 240; focus: false; d: p.d } }
    }
    Card { part: "disk"; x: 14; y: 14 + p.tall + 8; width: columns.width; height: 64; DiskPanel { anchors.fill: parent; d: p.d } }
}
