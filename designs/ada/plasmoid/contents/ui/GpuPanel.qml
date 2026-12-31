import QtQuick
import QtQuick.Layouts
import "cardprograms.js" as Card
import "core/i18n.js" as Lang
// Two numbers that say different things: how busy the card is, and how full its memory is. It can be full at two percent load.
Part {
    id: b
    readonly property bool known: b.d.gpuMemTotal > 0
    title: Lang.t("GPU"); heading: Lang.t("Using GPU memory"); lists: known && b.d.gpuLists
    entries: Card.readable(b.d.gpuPrograms, b.d.apps).map(p => ({ name: p.name, icon: p.icon, value: Lang.size(p.bytes) }))
    Figure { value: Style.pct(b.d.gpu); side: Style.deg(b.d.gpuTemp); sideNote: Style.known(graph.peak) ? Lang.t("Highest {percent}", { percent: Style.pct(graph.peak) }) : "" }
    Graph { id: graph; Layout.fillWidth: true; Layout.preferredHeight: b.known ? 52 : 104; values: b.d.gpuHistory }
    RowLayout {
        visible: b.known; Layout.fillWidth: true; Layout.topMargin: -2; spacing: 6
        T { text: b.d.gpuMem > 90 ? Lang.t("Memory is full") : Lang.t("GPU memory"); font.weight: Font.DemiBold; Layout.fillWidth: true; color: b.d.gpuMem > 90 ? Style.alarm : Style.text }
        T { text: Style.num(Style.gb(b.d.gpuMemUsed), 1); font.weight: Font.DemiBold; color: b.d.gpuMem > 90 ? Style.alarm : Style.text }
        T { text: "/ " + Style.num(Style.gb(b.d.gpuMemTotal), 1) + " GB"; color: Style.soft }
    }
    Bar { visible: b.known; Layout.fillWidth: true; Layout.topMargin: -6; value: b.d.gpuMem }
}
