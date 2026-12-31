import QtQuick
import "core/i18n.js" as Lang
// Part of the system panel: one low, wide horizon.
Item {
    id: p
    property var d
    readonly property real used: d.diskTotal > 0 ? (d.diskTotal - d.diskFree) / d.diskTotal * 100 : NaN
    Sky { anchors.fill: parent; radius: 17; rim: false; value: p.used; reach: 0.8; high: "#192338"; low: "#101827" }
    Glyph { x: 18; anchors.verticalCenter: parent.verticalCenter; name: "disk"; weight: 1.7; color: Style.soft }
    Label { id: name; x: 48; anchors.baseline: free.baseline; text: Lang.t("Disk"); font.weight: Font.Medium; color: "#d5d9e2" }
    Label { id: free; anchors.left: name.right; anchors.leftMargin: 18; anchors.verticalCenter: parent.verticalCenter; text: Lang.t("{size} free", { size: Style.size(p.d.diskTotal > 0 ? p.d.diskFree : NaN) }); font.pixelSize: 24; font.weight: Font.Light }
    Label { anchors.right: parent.right; anchors.rightMargin: 18; anchors.baseline: free.baseline; text: Style.known(p.used) ? Lang.t("{percent} full, {size} total", { percent: Style.pct(p.used), size: Style.size(p.d.diskTotal) }) : ""; font.pixelSize: 14; color: Style.soft }
}
