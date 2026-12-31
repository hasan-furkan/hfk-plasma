import QtQuick
import QtQuick.Layouts
import "core/i18n.js" as Lang
// One part of the system panel: figure and gauge on the left, the programs on the right.
Item {
    id: b
    property var d
    property string title
    default property alias figures: side.data
    property alias entries: list.entries
    property string heading: Lang.t("Highest CPU use")
    property bool lists: true
    readonly property real half: Math.floor((width - 2 * Style.pad - 28) / 2)
    ColumnLayout {
        id: side
        x: Style.pad; y: 20; width: b.lists ? b.half : b.width - 2 * Style.pad; spacing: 14
        T { text: b.title; font.weight: Font.DemiBold; Layout.fillWidth: true }
    }
    T { id: head; visible: b.lists; x: b.width - Style.pad - b.half; y: 20; width: b.half; text: b.heading; color: Style.soft }
    Programs { id: list; visible: b.lists; x: head.x; y: 48; width: b.half; most: 5 }
}
