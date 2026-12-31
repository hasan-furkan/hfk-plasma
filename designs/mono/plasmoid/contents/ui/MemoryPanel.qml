import QtQuick
import "core/i18n.js" as Lang
// Part of the system panel.
Body {
    id: p
    property var d
    readonly property bool ok: d.memTotal > 0
    readonly property var used: Style.gb(ok ? d.memUsed : NaN)
    inner: 236; side: 22; focus: false
    title: Lang.t("Memory")
    note: ok ? Lang.t("{size} total", { size: Style.gb(d.memTotal).join(" ") }) : ""
    Fig { size: 84; small: 28; value: p.used[0]; post: p.used[1] }
    Column {
        width: parent.width; spacing: 14
        Cells { width: parent.width; count: 22; blank: Style.lifted; share: p.d.mem }
        Pair { start: p.ok ? Lang.t("{percent} full", { percent: Lang.percent(p.d.mem) }) : ""; end: p.ok ? Lang.t("{size} free", { size: Style.gb(p.d.memTotal - p.d.memUsed).join(" ") }) : "" }
    }
    Programs { rows: 5; entries: (p.d.topMemory || []).slice(0, 5) }
}
