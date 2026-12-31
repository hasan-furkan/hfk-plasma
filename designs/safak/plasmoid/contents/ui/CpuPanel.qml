import QtQuick
import "core/i18n.js" as Lang
// Part of the system panel, in the size it is given.
Item {
    id: p
    property var d
    Hero {
        id: hero
        side: 18; size: 46; width: parent.width; height: 210; radius: 17; title: Lang.t("CPU"); note: Style.known(p.d.cpuTemp) ? Style.deg(p.d.cpuTemp) + "C" : ""
        figure: Style.pct(p.d.cpu)
        caption: ridge.peak > 0 ? Lang.t("Highest {percent}", { percent: Style.pct(ridge.peak) }) : ""
        Ridge { id: ridge; y: 116; width: parent.width; height: 94; values: p.d.cpuHistory }
    }
    ProgramList { x: 18; y: hero.height + 10; width: parent.width - 36; heading: Lang.t("Highest CPU use"); least: 25; entries: (p.d.topCpu || []).slice(0, 5) }
}
