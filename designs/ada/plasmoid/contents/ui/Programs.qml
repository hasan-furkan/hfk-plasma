import QtQuick
import "core/i18n.js" as Lang
Item {
    id: l
    property var entries: []
    property int most: 6
    property int rows: Math.min(3, most)         // only grows while the panel is open, so the panel does not jump with the list
    implicitHeight: rows * 36
    onShownChanged: rows = Math.max(rows, shown.length)
    readonly property var shown: (entries || []).slice(0, most)
    T { visible: !l.shown.length; height: 36; verticalAlignment: Text.AlignVCenter; text: Lang.t("Loading programs"); color: Style.soft }
    Column { Repeater {
        model: l.shown
        Item {
            id: row
            required property var modelData
            width: l.width; height: 36
            AppIcon { id: icon; anchors.verticalCenter: parent.verticalCenter; width: 22; height: 22; source: row.modelData.icon; name: row.modelData.name }
            T { x: 34; anchors.verticalCenter: parent.verticalCenter; width: parent.width - x - val.width - 12; text: row.modelData.name }
            T { id: val; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: row.modelData.value; font.weight: Font.DemiBold }
        }
    } }
}
