import QtQuick
import "core/i18n.js" as Lang
// Part of the system panel: the card's load as the figure; below it its memory, which can be full while the card is idle.
Body {
    id: p
    property var d
    readonly property bool known: d.gpuMemTotal > 0
    readonly property bool full: d.gpuMem >= 90
    inner: 236; side: 22; focus: false
    title: Lang.t("GPU")
    note: Style.deg(d.gpuTemp)
    Fig { size: 84; small: 28; pre: Style.before; post: Style.after; value: Style.num(p.d.gpu) }
    Column {
        width: parent.width; spacing: 14
        Cells { width: parent.width; count: 22; blank: Style.lifted; share: p.known ? p.d.gpuMem : p.d.gpu }
        Pair { visible: p.known; start: p.full ? Lang.t("Memory is almost full") : Lang.t("GPU memory"); end: Style.gb(p.d.gpuMemUsed)[0] + " / " + Style.gb(p.d.gpuMemTotal).join(" "); alert: p.full }
    }
    Programs { visible: p.known && p.d.gpuLists; rows: 5; entries: Style.gpuList(p.d.gpuPrograms, p.d.programs.item?.all) }
}
