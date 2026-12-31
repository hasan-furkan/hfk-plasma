import QtQuick
import QtQuick.Layouts
import "core/i18n.js" as Lang
ColumnLayout {
    id: l
    property var entries: []
    property string title
    property int most: 6
    property int row: 38
    property int sign: 24
    property string empty: Lang.t("Loading programs")
    spacing: 0
    Label { text: l.title; font.pixelSize: 13; color: Style.faint; Layout.bottomMargin: 6 }
    Label { visible: !(l.entries && l.entries.length); text: l.empty; color: Style.soft; Layout.preferredHeight: l.row }
    Repeater {
        model: Math.min(l.most, (l.entries || []).length)   // rows stay when the values change
        RowLayout {
            required property int index
            readonly property var modelData: l.entries[index] || ({})
            Layout.fillWidth: true; Layout.preferredHeight: l.row
            spacing: 12
            AppIcon { source: parent.modelData.icon || ""; name: parent.modelData.name || ""; Layout.preferredWidth: l.sign; Layout.preferredHeight: l.sign }
            Label { text: parent.modelData.name || ""; Layout.fillWidth: true; font.pixelSize: 15 }
            Label { text: parent.modelData.value || ""; font.pixelSize: 15; font.weight: Font.Medium }
        }
    }
}
