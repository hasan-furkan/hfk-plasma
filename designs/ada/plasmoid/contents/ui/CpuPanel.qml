import QtQuick
import QtQuick.Layouts
import "core/i18n.js" as Lang
Part {
    id: b
    title: Lang.t("CPU"); entries: b.d.topCpu
    Figure { value: Style.pct(b.d.cpu); side: Style.deg(b.d.cpuTemp); sideNote: Style.known(graph.peak) ? Lang.t("Highest {percent}", { percent: Style.pct(graph.peak) }) : "" }
    Graph { id: graph; Layout.fillWidth: true; Layout.preferredHeight: 104; values: b.d.cpuHistory }
}
