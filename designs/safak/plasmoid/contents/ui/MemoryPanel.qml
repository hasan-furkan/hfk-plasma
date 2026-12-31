import QtQuick
import "core/i18n.js" as Lang
// Part of the system panel, in the size it is given.
Item {
    id: p
    property var d
    Hero {
        id: hero
        side: 18; size: 46; width: parent.width; height: 210; radius: 17; title: Lang.t("Memory"); note: p.d.memTotal > 0 ? Lang.t("{size} total", { size: Style.size(p.d.memTotal) }) : ""
        figure: Style.amount(p.d.memUsed)[0]; unit: Style.amount(p.d.memUsed)[1]
        caption: p.d.memTotal > 0 ? Lang.t("{size} free", { size: Style.size(p.d.memTotal - p.d.memUsed) }) : ""
        value: p.d.memTotal > 0 ? p.d.mem : NaN
    }
    ProgramList { x: 18; y: hero.height + 10; width: parent.width - 36; heading: Lang.t("Highest memory use"); entries: (p.d.topMemory || []).slice(0, 5) }
}
