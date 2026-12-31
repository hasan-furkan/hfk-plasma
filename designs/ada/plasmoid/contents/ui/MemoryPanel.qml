import QtQuick
import QtQuick.Layouts
import "core/i18n.js" as Lang
Part {
    id: b
    title: Lang.t("Memory"); heading: Lang.t("Highest memory use"); entries: b.d.topMemory
    Figure { value: Style.pct(b.d.mem); side: Style.num(Style.gb(b.d.memUsed), 1) + " GB"; sideNote: Lang.t("{size} total", { size: Style.num(Style.gb(b.d.memTotal), 1) + " GB" }) }
    Bar { Layout.fillWidth: true; Layout.topMargin: 8; implicitHeight: 32; value: b.d.mem }
    T { text: Lang.t("{size} free", { size: Style.num(Style.gb(b.d.memTotal - b.d.memUsed), 1) + " GB" }); color: Style.soft }
}
