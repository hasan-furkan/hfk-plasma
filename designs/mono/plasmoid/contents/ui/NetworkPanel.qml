import QtQuick
import "core/i18n.js" as Lang
Body {
    id: p
    property var d
    property alias control: list.control
    readonly property var down: Style.rate(d.netDown)
    readonly property var up: Style.rate(d.netUp)
    title: Lang.t("Network")
    note: d.online ? d.networkName || Lang.t("Connected") : Lang.t("No connection")
    Item {
        width: parent.width; height: 66
        Fig { id: a; size: 64; small: 17; value: p.down[0]; post: p.down[1] }
        Fig { id: b; x: Math.round(parent.width / 2) + 4; size: 64; small: 17; value: p.up[0]; post: p.up[1] }
        Txt { y: 54; text: Lang.t("Download"); color: Style.soft; font.weight: Font.Normal }
        Txt { y: 54; x: b.x; text: Lang.t("Upload"); color: Style.soft; font.weight: Font.Normal }
    }
    Reach { id: list; focus: true }
}
