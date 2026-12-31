import QtQuick
import "core/i18n.js" as Lang
// Part of the system panel: one wide block.
Item {
    id: p
    property var d
    readonly property bool ok: d.diskTotal > 0
    readonly property var free: Style.gb(ok ? d.diskFree : NaN)
    readonly property real share: ok ? (d.diskTotal - d.diskFree) / d.diskTotal * 100 : NaN
    Txt { id: name; x: 22; y: 25; text: Lang.t("Disk"); font.pixelSize: 16 }
    Txt { x: 22; y: 47; text: Lang.t("free"); color: Style.soft; font.weight: Font.Normal }
    Fig { id: figure; x: name.x + name.width + 22; anchors.verticalCenter: parent.verticalCenter; size: 56; small: 20; value: p.free[0]; post: p.free[1] }
    Cells { x: figure.x + figure.implicitWidth + 28; anchors.verticalCenter: parent.verticalCenter; width: facts.x - x - 28; count: Math.max(10, Math.round(width / 11)); share: p.share; blank: Style.lifted }
    Column { id: facts; x: parent.width - width - 22; anchors.verticalCenter: parent.verticalCenter; spacing: 4
        Txt { anchors.right: parent.right; text: p.ok ? Lang.t("{percent} full", { percent: Lang.percent(p.share) }) : "" }
        Txt { anchors.right: parent.right; text: p.ok ? Lang.t("{size} total", { size: Style.gb(p.d.diskTotal).join(" ") }) : ""; color: Style.soft; font.weight: Font.Normal } }
}
