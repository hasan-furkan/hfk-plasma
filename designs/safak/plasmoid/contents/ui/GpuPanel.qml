import QtQuick
import "core/i18n.js" as Lang
// Part of the system panel, in the size it is given. Load as a mountain line, and below it the card's memory as a horizon of its own: it can be full while the card is idle.
Item {
    id: p
    property var d
    readonly property bool known: d.gpuMemTotal > 0
    readonly property bool lists: known && d.gpuLists
    readonly property bool full: d.gpuMem >= 90
    readonly property var holders: Style.gpuList(d.gpuPrograms, d.programs.item?.all)
    Hero {
        id: hero
        side: 18; size: 46; width: parent.width; height: p.lists ? 172 : p.known ? p.height - 100 : p.height; radius: 17; alone: !p.known; title: Lang.t("GPU"); note: Style.known(p.d.gpuTemp) ? Style.deg(p.d.gpuTemp) + "C" : ""
        figure: Style.pct(p.d.gpu)
        caption: ridge.peak > 0 ? Lang.t("Highest {percent}", { percent: Style.pct(ridge.peak) }) : ""
        Ridge { id: ridge; y: 108; width: parent.width; height: hero.height - y; footRadius: p.known ? 0 : 17; values: p.d.gpuHistory }
    }
    Item {
        id: store
        visible: p.known; x: 12; y: hero.height + 12; width: parent.width - 24; height: 76
        Sky { anchors.fill: parent; radius: 14; value: p.known ? p.d.gpuMem : NaN; reach: 0.8 }
        Label { x: 14; y: 14; text: Lang.t("GPU memory"); font.weight: Font.Medium }
        Label { x: 14; y: 36; text: p.full ? Lang.t("Almost full") : Lang.t("{size} free", { size: Style.size(p.d.gpuMemTotal - p.d.gpuMemUsed) }); font.pixelSize: 13; color: p.full ? Style.alarm : Style.soft }
        Label { id: of; anchors.right: parent.right; anchors.rightMargin: 14; anchors.baseline: used.baseline; text: "/ " + Style.size(p.d.gpuMemTotal); font.pixelSize: 14; color: Style.soft }
        Label { id: used; anchors.right: of.left; anchors.rightMargin: 6; y: 34; text: Style.amount(p.d.gpuMemUsed)[0]; font.pixelSize: 28; font.weight: Font.Light; color: p.full ? Style.alarm : Style.text }
    }
    ProgramList { visible: p.lists; x: 18; y: store.y + store.height + 6; width: parent.width - 36; heading: Lang.t("Using GPU memory"); entries: p.holders.slice(0, 4) }
}
