import QtQuick
import "core/i18n.js" as Lang
// Programs using the most. The height only grows while the panel is open, so it does not jump with every new list.
Item {
    id: p
    property var entries: []
    property int rows: 3
    onEntriesChanged: rows = Math.max(rows, Math.min(6, entries ? entries.length : 0))
    width: parent.width; height: rows * 36 - 10
    Repeater {
        model: p.entries ? p.entries.slice(0, 6) : []
        Item {
            id: line
            required property var modelData
            required property int index
            y: index * 36; width: p.width; height: 26
            AppIcon { width: 24; height: 24; y: 1; source: line.modelData.icon; name: line.modelData.name }
            Txt { x: 36; width: parent.width - 36 - v.width - 12; anchors.verticalCenter: parent.verticalCenter; text: line.modelData.name; font.pixelSize: 15; font.weight: Font.Normal }
            Txt { id: v; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: line.modelData.value; font.pixelSize: 15 }
        }
    }
    Txt { visible: !p.entries || !p.entries.length; text: Lang.t("Loading programs"); color: Style.faint; font.weight: Font.Normal; y: 4 }
}
