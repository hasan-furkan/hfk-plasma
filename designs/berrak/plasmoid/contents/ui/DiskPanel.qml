import QtQuick
import "core/i18n.js" as Lang
// Part of the system panel: one line.
Item {
    id: p
    property var d
    readonly property bool ok: Style.known(d.diskTotal) && d.diskTotal > 0 && Style.known(d.diskFree)
    readonly property real used: ok ? (d.diskTotal - d.diskFree) / d.diskTotal * 100 : NaN
    Symbol { x: 20; anchors.verticalCenter: parent.verticalCenter; name: "disk"; weight: 1.7 }
    Label { id: name; x: 50; anchors.verticalCenter: parent.verticalCenter; text: Lang.t("Disk"); font.weight: Font.Medium }
    Label { id: free; x: name.x + name.width + 18; anchors.baseline: name.baseline; text: p.ok ? Lang.t("{size} free", { size: Style.size(p.d.diskFree).join(" ") }) : "–"; font.pixelSize: 24; font.weight: Font.Light }
    Bar { x: free.x + free.width + 24; width: facts.x - x - 24; anchors.verticalCenter: parent.verticalCenter; height: 8; level: p.used }
    Label { id: facts; x: parent.width - width - 20; anchors.baseline: name.baseline; text: p.ok ? Lang.t("{percent} full, {size} total", { percent: Style.pct(p.used), size: Style.size(p.d.diskTotal).join(" ") }) : ""; font.pixelSize: Style.note; color: Style.soft }
}
