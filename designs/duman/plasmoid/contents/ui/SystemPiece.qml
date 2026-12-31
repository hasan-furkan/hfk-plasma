import QtQuick
import "core/i18n.js" as Lang
// Processor, graphics card, memory and disk in one piece. Resting on a value brings its part of the panel forward.
Piece {
    id: s
    readonly property var d: dock.d
    readonly property var watch: dock.watch
    property var shown: m => true        // is there a value for it, and room
    readonly property var widths: ({ cpu: c.implicitWidth, gpu: g.implicitWidth, memory: m.implicitWidth, disk: k.implicitWidth })
    readonly property bool card: (d.gpuMemTotal ?? 0) > 0
    // the widest text a size can become, from the size of the whole
    function widest(total) { return total >= 107374182400 ? "888 GB" : total >= 10737418240 ? Lang.number(88.8, 1) + " GB" : Lang.number(8.8, 1) + " GB" }
    // free disk in whole GB: a decimal there says nothing
    function free(b) { return b >= 1073741824000 ? Style.size(b) : Math.round(b / 1073741824) + " GB" }
    module: "system"; plate: false; tint: Style.text; strength: 0.03; padLeft: 5; padRight: 5; spacing: 0
    Accessible.name: Lang.t("System")
    SystemCell { id: c; visible: s.shown("cpu"); piece: s; part: "cpu"; label: Lang.t("CPU"); glyph: "cpu"; tint: Style.cpu
        text: Style.pct(s.d.cpu); sub: Style.known(s.d.cpuTemp) ? Style.deg(s.d.cpuTemp) : ""; subWidest: sub ? "88°" : ""; subAlarm: s.watch.cpuHot }
    // the load gives way to the temperature only when that is too high
    SystemCell { id: g; visible: s.shown("gpu"); piece: s; part: "gpu"; label: Lang.t("GPU"); glyph: "gpu"; tint: Style.gpu
        text: s.watch.gpuHot && s.card ? Style.deg(s.d.gpuTemp) : Style.pct(s.d.gpu); alarm: s.watch.gpuHot && s.card
        sub: s.card ? Style.size(s.d.gpuMemUsed) : Style.known(s.d.gpuTemp) ? Style.deg(s.d.gpuTemp) : ""; subWidest: s.card ? s.widest(s.d.gpuMemTotal) : sub ? "100°" : ""; subAlarm: s.card ? s.watch.gpuFull : s.watch.gpuHot }
    SystemCell { id: m; visible: s.shown("memory"); piece: s; part: "memory"; label: Lang.t("Memory"); glyph: "memory"; tint: Style.memory
        text: s.d.memTotal > 0 ? Style.pct(s.d.mem) : "–"; alarm: s.watch.memFull; sub: s.d.memTotal > 0 ? Style.size(s.d.memUsed) : "–"; subWidest: s.widest(s.d.memTotal) }
    SystemCell { id: k; visible: s.shown("disk"); piece: s; part: "disk"; label: Lang.t("Disk"); glyph: "disk"; tint: Style.disk
        text: s.d.diskTotal > 0 ? s.free(s.d.diskFree) : "–"; widest: s.d.diskTotal >= 1073741824000 ? Lang.number(8.88, 2) + " TB" : "888 GB"; alarm: s.watch.diskFull; sub: Lang.t("free"); subWidest: Lang.t("free") }
}
