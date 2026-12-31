import QtQuick
import "core/i18n.js" as Lang
Column {
    id: l
    property var entries: []
    property int count: 5
    property string heading
    spacing: 0
    Label { text: l.heading; font.pixelSize: Style.note; color: Style.soft; height: 26; verticalAlignment: Text.AlignTop }
    Repeater {
        model: (l.entries || []).slice(0, l.count)
        Item {
            id: row
            required property var modelData
            width: l.width; height: 38
            AppIcon { width: 24; height: 24; anchors.verticalCenter: parent.verticalCenter; name: row.modelData.name; source: row.modelData.icon }
            Label { x: 38; width: parent.width - 38 - amount.width - 10; anchors.verticalCenter: parent.verticalCenter; text: row.modelData.name }
            Label { id: amount; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: row.modelData.value; font.weight: Font.Medium }
        }
    }
    Label { visible: !(l.entries || []).length; height: 38; verticalAlignment: Text.AlignVCenter; text: Lang.t("Loading programs"); color: Style.faint }
}
