import QtQuick
import "core/i18n.js" as Lang
Body {
    id: p
    property var d
    property int shift: 0     // months away from this one
    readonly property date today: d.now
    readonly property date first: new Date(today.getFullYear(), today.getMonth() + shift, 1)
    readonly property int lead: Lang.lead(first)
    readonly property int days: new Date(first.getFullYear(), first.getMonth() + 1, 0).getDate()
    readonly property real cell: inner / 7
    title: Lang.dayMonth(today)
    note: Lang.weekday(today)
    Fig { readonly property var parts: Lang.clock(p.d.now); size: parts[1] ? 100 : 128; small: 28; value: parts[0]; post: parts[1]; x: -2 }
    Rectangle { width: parent.width; height: 1; color: Style.edge }
    Item {
        width: parent.width; height: 32
        Txt { anchors.verticalCenter: parent.verticalCenter; text: Lang.month(p.first) + " " + p.first.getFullYear(); font.pixelSize: 16
            MouseArea { anchors.fill: parent; enabled: p.shift !== 0; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: p.shift = 0 } }
        Push { anchors.right: parent.right; anchors.rightMargin: 38; width: 32; symbol: 16; glyph: "left"; label: Lang.t("Previous month"); onClicked: p.shift-- }
        Push { anchors.right: parent.right; width: 32; symbol: 16; glyph: "right"; label: Lang.t("Next month"); onClicked: p.shift++ }
    }
    Column {
        width: parent.width; spacing: 6
        Row { Repeater { model: Lang.weekdays()
            Txt { required property string modelData; width: p.cell; horizontalAlignment: Text.AlignHCenter; text: modelData; font.pixelSize: 12; font.weight: Font.Normal; color: Style.faint } } }
        Grid {
            columns: 7
            Repeater {
                model: 42
                Item {
                    id: day
                    required property int index
                    readonly property int n: index - p.lead + 1
                    readonly property bool inside: n >= 1 && n <= p.days
                    readonly property date date: new Date(p.first.getFullYear(), p.first.getMonth(), n)
                    readonly property bool now: inside && p.shift === 0 && n === p.today.getDate()
                    width: p.cell; height: 40
                    Rectangle { visible: day.now; anchors.centerIn: parent; width: 38; height: 38; radius: 12; color: Style.accent }
                    Fig { anchors.centerIn: parent; size: 17; value: day.date.getDate(); color: day.now ? Style.ink : !day.inside ? "#44484b" : day.date.getDay() % 6 === 0 ? "#8b8f92" : Style.text }
                }
            }
        }
    }
}
