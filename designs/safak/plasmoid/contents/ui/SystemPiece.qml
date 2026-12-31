import QtQuick
import "core/i18n.js" as Lang
// Processor, graphics card, memory and disk as one stretch of sky, each with its own light on the horizon. Resting on a value brings its part of the panel forward.
Item {
    id: s
    property var dock
    readonly property string module: "system"
    readonly property var d: dock.d
    property var shown: m => true               // is there a value for it, and room
    readonly property var widths: ({ cpu: cpu.width, gpu: gpu.width, memory: mem.width, disk: disk.width })
    // the longest number a size can become, from the size of the whole
    function most(total) { return total >= 107374182400 ? "888" : total >= 10737418240 ? Lang.number(88.8, 1) : Lang.number(8.8, 1) }
    readonly property var visibles: dock.group.parts.filter(m => shown(m))
    width: row.width; height: 56
    Accessible.role: Accessible.Grouping; Accessible.name: Lang.t("System")
    component Cell: Item {
        id: c
        property string part
        property string label
        property string glyph: part
        property alias level: sky.value
        property alias unit: r.unit
        property alias unitColor: r.unitColor
        property alias value: r.value
        property alias widest: r.widest
        property alias widestUnit: r.widestUnit
        readonly property bool open: s.dock.group.lit(part)
        readonly property bool first: s.visibles[0] === part
        readonly property bool last: s.visibles[s.visibles.length - 1] === part
        visible: s.shown(part)
        width: Math.ceil(r.width) + 53; height: 56
        Accessible.role: Accessible.Button; Accessible.name: label + " " + value
        Accessible.onPressAction: s.dock.toggle(part)
        Sky { id: sky; anchors.fill: parent; rim: false; corners: [c.first ? 17 : 0, c.last ? 17 : 0, c.last ? 17 : 0, c.first ? 17 : 0]
            high: c.open ? "#2b3a56" : area.pressed ? "#141c2b" : area.containsMouse ? "#243149" : "#1a2436"
            low: c.open ? "#141c2c" : "#0d131f" }
        Rectangle { visible: !c.first; y: 12; width: 1; height: 32; color: Style.line }
        Glyph { x: 13; y: 18; width: 20; height: 20; weight: 1.7; name: c.glyph; color: c.open ? Style.text : Style.soft }
        Reading { id: r; x: 41; word: c.label }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: if (containsMouse) s.dock.group.rest(c.part)
            onClicked: s.dock.toggle(c.part) }
    }
    Row {
        id: row
        Cell { id: cpu; part: "cpu"; label: Lang.t("CPU"); level: s.d.cpu; value: Style.pct(s.d.cpu); unit: Style.known(s.d.cpuTemp) ? Style.deg(s.d.cpuTemp) : ""; widest: Style.pct(100); widestUnit: unit ? "88°" : "" }
        Cell { id: gpu; part: "gpu"; label: Lang.t("GPU"); level: s.d.gpu; value: Style.pct(s.d.gpu); unit: s.d.gpuMemTotal > 0 ? Style.size(s.d.gpuMemUsed) : Style.known(s.d.gpuTemp) ? Style.deg(s.d.gpuTemp) : ""; unitColor: s.d.gpuMem >= 90 ? Style.alarm : "#d3d3dc"; widest: Style.pct(100); widestUnit: s.d.gpuMemTotal > 0 ? s.most(s.d.gpuMemTotal) + " GB" : unit ? "88°" : "" }
        Cell { id: mem; part: "memory"; label: Lang.t("Memory"); level: s.d.memTotal > 0 ? s.d.mem : NaN; value: Style.amount(s.d.memUsed)[0]; unit: Style.amount(s.d.memUsed)[1]; widest: s.most(s.d.memTotal); widestUnit: "GB" }
        Cell { id: disk; part: "disk"; label: Lang.t("Disk"); level: s.d.diskTotal > 0 ? (s.d.diskTotal - s.d.diskFree) / s.d.diskTotal * 100 : NaN; value: Style.amount(s.d.diskTotal > 0 ? s.d.diskFree : NaN)[0]; unit: s.d.diskTotal > 0 ? Lang.t("{unit} free", { unit: Style.amount(s.d.diskFree)[1] }) : ""; widest: "888"; widestUnit: Lang.t("{unit} free", { unit: "GB" }) }
    }
    Rectangle { anchors.fill: parent; radius: 17; color: "transparent"; border.width: 1; border.color: Qt.rgba(0.78, 0.86, 1, 0.11) }
    Component.onCompleted: dock.register(module, s)
}
