import QtQuick
import QtQuick.Layouts
import "core/i18n.js" as Lang
// Little data, so one figure carries the panel: what is still free.
PanelBody {
    id: p
    property var d
    readonly property bool known: d.diskTotal > 0
    readonly property real used: known ? (d.diskTotal - d.diskFree) / d.diskTotal * 100 : NaN
    readonly property var figure: (known ? Style.size(d.diskFree) : "–").split(" ")
    contentWidth: 232
    title: Lang.t("Disk")
    spacing: 0
    Row {
        Layout.topMargin: -2; Layout.leftMargin: -3
        spacing: 9
        Label { id: big; text: p.figure[0]; font.pixelSize: 72; font.weight: Font.Light; font.letterSpacing: -2; height: 76 }
        Column {
            anchors.baseline: big.baseline
            anchors.baselineOffset: -41
            Label { text: p.figure[1] || ""; font.pixelSize: 20; height: 24 }
            Label { text: Lang.t("free"); font.pixelSize: 15; color: Style.soft; height: 22 }
        }
    }
    Meter { Layout.fillWidth: true; Layout.topMargin: 16; implicitHeight: 8; value: p.used; tint: p.used > 90 ? Style.alarm : Style.disk }
    RowLayout {
        Layout.fillWidth: true; Layout.topMargin: 10
        Label { text: Lang.t("{percent} full", { percent: Style.pct(p.used) }); font.pixelSize: 13; color: p.used > 90 ? Style.alarm : Style.soft; Layout.fillWidth: true }
        Label { text: Lang.t("{size} total", { size: p.known ? Style.size(p.d.diskTotal) : "–" }); font.pixelSize: 13; color: Style.faint }
    }
}
