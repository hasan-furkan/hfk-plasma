import QtQuick
import QtQuick.Layouts
import "core/i18n.js" as Lang
Body {
    id: b
    spacing: 14; foot: 8
    property int shift: 0
    readonly property int year: b.d.now.getFullYear()
    readonly property int month: b.d.now.getMonth()
    readonly property int today: b.d.now.getDate()
    readonly property date first: new Date(year, month + shift, 1)
    readonly property int lead: Lang.lead(first)
    readonly property int days: new Date(year, month + shift + 1, 0).getDate()
    Keys.onLeftPressed: shift--
    Keys.onRightPressed: shift++
    RowLayout {
        Layout.fillWidth: true; Layout.leftMargin: 2; Layout.rightMargin: -8; spacing: 0
        T { text: Lang.month(b.first); font.pixelSize: 25; font.weight: Font.DemiBold }
        T { text: b.first.getFullYear(); font.pixelSize: 25; font.weight: Font.Light; color: Style.soft; Layout.leftMargin: 8; Layout.fillWidth: true }
        Round { glyph: "left"; label: Lang.t("Previous month"); implicitWidth: 36; implicitHeight: 36; onClicked: b.shift-- }
        Round { glyph: "right"; label: Lang.t("Next month"); implicitWidth: 36; implicitHeight: 36; onClicked: b.shift++ }
    }
    Grid {
        Layout.alignment: Qt.AlignHCenter
        columns: 7
        Repeater { model: Lang.weekdays()
            T { required property string modelData; required property int index; width: 44; height: 28; horizontalAlignment: Text.AlignHCenter; text: modelData; font.pixelSize: 13; color: Style.faint } }
        Repeater { model: 42
            Item {
                id: cell
                required property int index
                readonly property date day: new Date(b.year, b.month + b.shift, index - b.lead + 1)
                readonly property bool inside: index >= b.lead && index < b.lead + b.days
                readonly property bool now: inside && b.shift === 0 && day.getDate() === b.today
                width: 44; height: 40
                visible: index < Math.ceil((b.lead + b.days) / 7) * 7
                Rectangle { visible: cell.now; anchors.centerIn: parent; width: 36; height: 36; radius: 18; color: Style.accent }
                T { anchors.centerIn: parent; text: cell.day.getDate(); font.weight: cell.now ? Font.Bold : Font.Medium
                    color: cell.now ? Style.ink : !cell.inside ? "#56575c" : cell.day.getDay() % 6 === 0 ? Style.soft : Style.text }
            } }
    }
}
