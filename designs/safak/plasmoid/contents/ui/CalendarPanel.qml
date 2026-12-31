import QtQuick
import "core/i18n.js" as Lang
Item {
    id: p
    property var d
    property int offset: 0
    readonly property date today: d.now
    readonly property date first: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    readonly property int lead: Lang.lead(first)
    readonly property int days: new Date(first.getFullYear(), first.getMonth() + 1, 0).getDate()
    implicitWidth: 364; implicitHeight: hero.height + 62 + 28 + 42 * 6 + 14
    Hero {
        id: hero
        width: parent.width; title: p.d.greeting; note: p.d.dateLong; readonly property var parts: Lang.clock(p.d.now); figure: parts[0]; unit: parts[1]
        value: (p.today.getHours() * 60 + p.today.getMinutes()) / 14.4
    }
    Label { x: 28; y: hero.height + 20; text: Lang.capital(Lang.month(p.first)) + " " + p.first.getFullYear(); font.pixelSize: 17; font.weight: Font.Medium
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: p.offset = 0 } }
    IconButton { x: parent.width - 96; y: hero.height + 11; name: "left"; label: Lang.t("Previous month"); glyph: 18; onClicked: p.offset-- }
    IconButton { x: parent.width - 56; y: hero.height + 11; name: "right"; label: Lang.t("Next month"); glyph: 18; onClicked: p.offset++ }
    Row { x: 14; y: hero.height + 60
        Repeater { model: Lang.weekdaysNarrow()
            Label { required property string modelData; width: 48; height: 28; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; text: modelData; font.pixelSize: 13; color: Style.faint } } }
    Grid {
        x: 14; y: hero.height + 90; columns: 7
        Repeater {
            model: 42
            Item {
                id: c
                required property int index
                readonly property int n: index - p.lead + 1
                readonly property date date: new Date(p.first.getFullYear(), p.first.getMonth(), n)
                readonly property bool inside: n >= 1 && n <= p.days
                readonly property bool now: inside && p.offset === 0 && n === p.today.getDate()
                width: 48; height: 42
                Rectangle { visible: c.now; anchors.centerIn: parent; width: 40; height: 36; radius: 12
                    gradient: Gradient { GradientStop { position: 0; color: "#dd9f92" } GradientStop { position: 1; color: "#f9d0aa" } } }
                Label { anchors.centerIn: parent; font.weight: c.now ? Font.DemiBold : Font.Normal
                    text: c.date.getDate()
                    color: c.now ? Style.ink : !c.inside ? "#4a5469" : c.date.getDay() % 6 === 0 ? "#d5a29c" : Style.text }
            }
        }
    }
}
