import QtQuick
import "core/i18n.js" as Lang
// Part of the system panel.
Body {
    id: p
    property var d
    inner: 236; side: 22; focus: false
    title: Lang.t("CPU")
    note: Style.deg(d.cpuTemp)
    Fig { size: 84; small: 28; pre: Style.before; post: Style.after; value: Style.num(p.d.cpu) }
    Bars { width: parent.width; height: 56; count: 48; values: p.d.cpuHistory; ceiling: Math.max(25, ...Array.from(p.d.cpuHistory || []).filter(v => Style.known(v))) }
    Programs { rows: 5; entries: (p.d.topCpu || []).slice(0, 5) }
}
