import QtQuick
import "core/i18n.js" as Lang
// Processor, graphics card, memory and disk under one lens: sign, value and a level each. Resting on a value brings its part of the panel forward.
Piece {
    id: s
    readonly property var d: dock.d
    property var shown: m => true               // is there a value for it, and room
    readonly property var widths: ({ cpu: 94, gpu: 108, memory: 108, disk: 108 })
    width: row.width + 12
    Accessible.name: Lang.t("System")
    component Cell: Item {
        id: c
        property string part
        property string name
        property string value
        property string unit: "%"
        property bool unitFirst: Lang.percentFirst()
        property string label
        property real level: NaN
        visible: s.shown(part)
        width: s.widths[part]; height: 56
        Accessible.role: Accessible.Button; Accessible.name: name + " " + value
        Accessible.onPressAction: s.dock.toggle(part)
        Shade { x: 1; width: parent.width - 2; y: 5; height: 46; radius: 15; open: s.dock.group.lit(c.part); hover: m.containsMouse; down: m.pressed }
        Symbol { x: 12; y: 18; width: 20; height: 20; weight: 1.7; name: c.part }
        Pair { x: 41; width: c.width - 47; value: c.value; unit: c.value === "–" ? "" : c.unit; unitFirst: c.unitFirst; label: c.label }
        Rectangle {
            x: 41; width: c.width - 53; y: 46; height: 2; radius: 1; color: Qt.rgba(1, 1, 1, 0.16)
            Rectangle { height: 2; radius: 1; color: Style.known(c.level) && c.level >= 90 ? Style.alarm : Style.text
                width: Style.known(c.level) ? Math.round(parent.width * Math.max(0, Math.min(100, c.level)) / 100) : 0 }
        }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: if (containsMouse) s.dock.group.rest(c.part)
            onClicked: s.dock.toggle(c.part) }
    }
    Row {
        id: row
        x: 6
        Cell { part: "cpu"; name: Lang.t("CPU"); value: Style.num(s.d.cpu); label: Style.deg(s.d.cpuTemp) || Lang.t("CPU"); level: s.d.cpu }
        Cell { part: "gpu"; name: Lang.t("GPU"); value: Style.num(s.d.gpu)
            readonly property bool full: s.d.gpuMem > 90          // a card can be full while it does nothing
            label: full ? Lang.t("Full") : s.d.gpuMemTotal > 0 ? Style.size(s.d.gpuMemUsed).join(" ") : Style.deg(s.d.gpuTemp) || Lang.c("short", "GPU"); level: full ? s.d.gpuMem : s.d.gpu }
        Cell { part: "memory"; name: Lang.t("Memory"); value: s.d.memTotal > 0 ? Style.num(s.d.mem) : "–"; label: Style.size(s.d.memTotal > 0 ? s.d.memUsed : NaN).join(" "); level: s.d.mem }
        Cell { part: "disk"; name: Lang.t("Disk"); readonly property var free: Style.size(s.d.diskTotal > 0 ? s.d.diskFree : NaN); value: free[0]; unit: free[1]; unitFirst: false; label: Lang.t("free"); level: s.d.diskTotal > 0 ? (s.d.diskTotal - s.d.diskFree) / s.d.diskTotal * 100 : NaN }
    }
    Component.onCompleted: dock.register("system", s)
}
