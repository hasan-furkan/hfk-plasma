import QtQuick
import "cardprograms.js" as Card
import "core/i18n.js" as Lang
// The card's load, and how full its memory is: it can be full at two percent load.
LoadPanel {
    id: p
    property var d
    readonly property bool known: d.gpuMemTotal > 0
    readonly property bool full: d.gpuMem > 90
    title: Lang.t("GPU"); value: d.gpu; temp: d.gpuTemp; history: d.gpuHistory
    tail: known ? 22 : 0; tall: known ? 120 : 148
    Column {
        visible: p.known; width: p.inner; spacing: 10
        Item {
            width: parent.width; height: 24
            Label { id: name; anchors.verticalCenter: parent.verticalCenter; text: p.full ? Lang.t("GPU memory is almost full") : Lang.t("GPU memory"); font.weight: Font.Medium; color: p.full ? Style.alarm : Style.text }
            Label { id: total; anchors.right: parent.right; anchors.baseline: name.baseline; text: " / " + Style.size(p.d.gpuMemTotal).join(" "); color: Style.soft }
            Label { anchors.right: total.left; anchors.baseline: name.baseline; text: Style.size(p.d.gpuMemUsed)[0]; font.pixelSize: Style.figure; font.weight: Font.Medium }
        }
        Bar { width: parent.width; height: 12; radius: 4; level: p.d.gpuMem }
    }
    ProgramList { visible: p.known && p.d.gpuLists && (p.d.gpuPrograms || []).length > 0; width: p.inner; count: 4; heading: Lang.t("Using GPU memory")
        entries: Card.readable(p.d.gpuPrograms, p.d.apps).map(e => ({ name: e.name, icon: e.icon, value: Lang.size(e.bytes) })) }
}
