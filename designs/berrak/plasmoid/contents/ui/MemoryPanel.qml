import QtQuick
import "core/i18n.js" as Lang
// Part of the system panel.
PanelBody {
    id: p
    property var d
    readonly property bool ok: Style.known(d.memTotal) && d.memTotal > 0
    readonly property var largest: (d.topMemory || []).slice(0, 6)
    title: Lang.t("Memory"); note: Style.pct(ok ? d.mem : NaN)
    tail: 22
    Hero { value: p.ok ? Style.size(p.d.memUsed)[0] : "–"; unit: p.ok ? "/ " + Style.size(p.d.memTotal).join(" ") : "" }
    Item {   // the whole memory as one bar: the largest programs first, then the rest, then what is free. Dark cuts part them
        id: strip
        width: p.inner; height: 12
        Rectangle { anchors.fill: parent; radius: 4; color: Qt.rgba(1, 1, 1, 0.12) }
        Rectangle { height: 12; radius: 4; color: Style.text; width: p.ok ? parent.width * Math.min(1, p.d.memUsed / p.d.memTotal) : 0 }
        Row {
            Repeater { model: p.ok ? p.largest : []
                Item { required property var modelData
                    height: 12; width: Math.max(3, Math.floor(strip.width * modelData.amount / p.d.memTotal))
                    Rectangle { anchors.right: parent.right; width: 2; height: 12; color: "#33404c" } } }
        }
    }
    ProgramList { width: p.inner; count: 6; heading: Lang.t("Highest memory use"); entries: p.largest }
}
