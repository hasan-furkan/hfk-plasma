import QtQuick
import QtQuick.Layouts
import "core/i18n.js" as Lang
PanelBody {
    id: p
    property var d
    property int shift: 0
    readonly property int year: d.now.getFullYear()
    readonly property int month: d.now.getMonth()
    readonly property int today: d.now.getDate()
    readonly property date first: new Date(year, month + shift, 1)
    readonly property int lead: Lang.lead(first)
    contentWidth: 336
    title: Lang.dayMonth(d.now)
    note: Lang.weekday(d.now)
    Keys.onLeftPressed: shift--
    Keys.onRightPressed: shift++
    RowLayout {
        Layout.fillWidth: true; Layout.topMargin: -6; spacing: 0
        Label { text: Lang.month(p.first) + " " + p.first.getFullYear(); font.pixelSize: 15; font.weight: Font.Medium; Layout.fillWidth: true
            MouseArea { anchors.fill: parent; onClicked: p.shift = 0 } }
        IconButton { size: 32; glyphSize: 18; glyph: "left"; label: Lang.t("Previous month"); onClicked: p.shift-- }
        IconButton { size: 32; glyphSize: 18; glyph: "right"; label: Lang.t("Next month"); onClicked: p.shift++; Layout.rightMargin: -7 }
    }
    Grid {
        columns: 7; Layout.topMargin: -6
        Repeater {
            model: Lang.weekdaysNarrow()
            Label { required property string modelData; required property int index; width: 48; height: 30; horizontalAlignment: Text.AlignHCenter; text: modelData; font.pixelSize: 13; color: Style.faint }
        }
        Repeater {
            model: 42
            Item {
                id: cell
                required property int index
                readonly property date day: new Date(p.first.getFullYear(), p.first.getMonth(), index - p.lead + 1)
                readonly property bool inside: day.getMonth() === p.first.getMonth()
                readonly property bool now: day.getDate() === p.today && day.getMonth() === p.month && day.getFullYear() === p.year
                width: 48; height: 40
                Rectangle { anchors.centerIn: parent; width: 36; height: 36; radius: 18; color: Style.accent; visible: cell.now }
                Label { anchors.centerIn: parent; text: cell.day.getDate(); font.pixelSize: 15; font.weight: cell.now ? Font.DemiBold : Font.Normal
                    color: cell.now ? Style.ink : !cell.inside ? "#5d6165" : cell.day.getDay() % 6 === 0 ? Style.soft : Style.text }
            }
        }
    }
}
