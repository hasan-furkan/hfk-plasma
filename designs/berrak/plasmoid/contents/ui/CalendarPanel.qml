import QtQuick
import "core/i18n.js" as Lang
PanelBody {
    id: p
    property var d
    property int shift: 0
    readonly property date now: d.now
    readonly property date first: new Date(now.getFullYear(), now.getMonth() + shift, 1)
    readonly property int lead: Lang.lead(first)
    readonly property int length: new Date(first.getFullYear(), first.getMonth() + 1, 0).getDate()
    readonly property int cell: 48
    inner: 7 * cell
    title: d.greeting; note: d.dateLong
    spacing: 16; tail: 20
    Keys.onLeftPressed: shift--
    Keys.onRightPressed: shift++
    Hero { readonly property var parts: Lang.clock(p.now); value: parts[0]; unit: (Qt.formatTime(p.now, "ss") + " " + parts[1]).trim() }
    Rectangle { width: p.inner; height: 1; color: Style.line }
    Item {
        width: p.inner; height: 32
        Label { x: 1; anchors.verticalCenter: parent.verticalCenter; font.weight: Font.Medium
            text: p.first.getFullYear() === p.now.getFullYear() ? Lang.month(p.first) : Lang.month(p.first) + " " + p.first.getFullYear() }
        Row { anchors.right: parent.right; anchors.rightMargin: -4; anchors.verticalCenter: parent.verticalCenter
            IconButton { width: 36; height: 36; symbol: "left"; hint: Lang.t("Previous month"); glyph: 18; onClicked: p.shift-- }
            IconButton { width: 36; height: 36; symbol: "right"; hint: Lang.t("Next month"); glyph: 18; onClicked: p.shift++ } }
    }
    Grid {
        columns: 7
        Repeater { model: Lang.weekdaysNarrow()
            Label { required property string modelData; width: p.cell; height: 28; horizontalAlignment: Text.AlignHCenter; text: modelData; font.pixelSize: Style.note; color: Style.soft } }
        Repeater { model: 42
            Item {
                id: day
                required property int index
                readonly property int n: index - p.lead + 1
                readonly property bool inside: n >= 1 && n <= p.length
                readonly property bool today: inside && p.shift === 0 && n === p.now.getDate()
                width: p.cell; height: 38
                Rectangle { anchors.centerIn: parent; width: 36; height: 36; radius: 13; visible: day.today; color: Style.accent }
                Label { anchors.centerIn: parent; text: new Date(p.first.getFullYear(), p.first.getMonth(), day.n).getDate()
                    font.weight: day.today ? Font.Bold : Font.Normal
                    color: day.today ? Style.ink : day.inside ? Style.text : Style.alpha(Style.faint, 0.6) }
            } }
    }
}
