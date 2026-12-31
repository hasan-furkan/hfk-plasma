import QtQuick
import "core/i18n.js" as Lang
// Processor, graphics card, memory and disk in one block: four large figures, each with its sign. Resting on a value brings its part of the panel forward.
Piece {
    id: s
    readonly property var d: dock.d
    property var shown: m => true               // is there a value for it, and room
    readonly property var widths: ({ cpu: cpu.width, gpu: gpu.width, memory: mem.width, disk: disk.width })
    label: Lang.t("System"); pad: 5; spacing: 0
    // the longest a size can become, from the size of the whole
    function most(total) { return total >= 107374182400 ? "888 GB" : total >= 10737418240 ? Lang.number(88.8, 1) + " GB" : Lang.number(8.8, 1) + " GB" }
    component Cell: Item {
        id: c
        property string part
        property string name
        property string under
        property bool alert: false
        property alias pre: f.pre
        property alias post: f.post
        property alias value: f.value
        property alias widest: f.widest
        property string most             // the widest second line
        TextMetrics { id: line; font: below.font; text: c.most }
        readonly property bool open: s.dock.group.lit(part)
        visible: s.shown(part)
        width: Math.ceil(f.implicitWidth + 7 + Math.max(17, line.advanceWidth)) + 20; height: 52
        Accessible.role: Accessible.Button; Accessible.name: name + " " + pre + value + post
        Accessible.onPressAction: s.dock.toggle(part)
        Rectangle { anchors.centerIn: parent; width: parent.width; height: 42; radius: 11
            color: c.open ? Style.text : m.pressed ? Style.lifted : m.containsMouse ? Style.raised : "transparent"
            Behavior on color { ColorAnimation { duration: Style.fast } } }
        Item {
            x: 10; y: 14
            Fig { id: f; color: c.open ? Style.ink : Style.text; quiet: c.open ? "#5b5e60" : Style.soft }
            Glyph { x: f.implicitWidth + 7; y: c.under ? -4 : 4; width: 16; height: 16; name: c.part; color: c.open ? Style.ink : Style.text }
            Txt { id: below; x: f.implicitWidth + 7; y: 24 - baselineOffset; text: c.under; font.pixelSize: 13; color: c.alert ? Style.accent : c.open ? "#5b5e60" : Style.soft }
        }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: if (containsMouse) s.dock.group.rest(c.part)
            onClicked: s.dock.toggle(c.part) }
    }
    Cell { id: cpu; part: "cpu"; name: Lang.t("CPU"); pre: Style.before; post: Style.after; value: Style.num(s.d.cpu); widest: "88"; most: "88 °C"; under: Style.deg(s.d.cpuTemp) }
    Cell { id: gpu; part: "gpu"; name: Lang.t("GPU"); pre: Style.before; post: Style.after; value: Style.num(s.d.gpu); widest: "88"; most: s.d.gpuMemTotal > 0 ? s.most(s.d.gpuMemTotal) : "88 °C"; under: s.d.gpuMemTotal > 0 ? Style.gb(s.d.gpuMemUsed).join(" ") : Style.deg(s.d.gpuTemp); alert: s.d.gpuMem >= 90 }
    Cell { id: mem; part: "memory"; name: Lang.t("Memory"); pre: Style.before; post: Style.after; value: s.d.memTotal > 0 ? Style.num(s.d.mem) : "–"; widest: "88"; most: s.most(s.d.memTotal); under: Style.gb(s.d.memUsed).join(" ") }
    Cell { id: disk; part: "disk"; name: Lang.t("Disk"); readonly property var free: Style.gb(s.d.diskTotal > 0 ? s.d.diskFree : NaN); value: free[0]; widest: "888"; most: Lang.t("{unit} free", { unit: "GB" }); under: Lang.t("{unit} free", { unit: free[1] }) }
    Component.onCompleted: dock.register("system", s)
}
