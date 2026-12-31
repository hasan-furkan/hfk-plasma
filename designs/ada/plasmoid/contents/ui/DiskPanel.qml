import QtQuick
import QtQuick.Layouts
import "core/i18n.js" as Lang
// One strong figure over one capsule that fills up.
Part {
    id: b
    readonly property bool known: b.d.diskTotal > 0
    readonly property real used: known ? b.d.diskTotal - b.d.diskFree : NaN
    readonly property var free: known ? Style.big(b.d.diskFree) : ["–", ""]
    title: Lang.t("Disk"); lists: false
    Figure { Layout.topMargin: 6; size: 72; value: b.free[0]; unit: b.known ? Lang.t("{unit} free", { unit: b.free[1] }) : "" }
    Bar { Layout.fillWidth: true; Layout.topMargin: 8; implicitHeight: 32; value: b.known ? b.used / b.d.diskTotal * 100 : NaN }
    RowLayout {
        visible: b.known
        T { text: Lang.t("{size} used", { size: Style.big(b.used).join(" ") }); Layout.fillWidth: true }
        T { text: Lang.t("{size} total", { size: Style.big(b.d.diskTotal).join(" ") }); color: Style.soft }
    }
}
