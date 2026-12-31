import QtQuick
import "core/i18n.js" as Lang
// Programs and what they take; the line under a row is lit as far as its share of the largest (or of "least").
Column {
    id: l
    property var entries: []
    property string heading
    property string waiting: Lang.t("Loading programs")
    property real least: 1e-6          // the smallest value that may fill a whole line
    readonly property real most: Math.max(least, ...(entries || []).map(e => e.amount))
    Label { height: 34; verticalAlignment: Text.AlignVCenter; text: l.heading; font.pixelSize: 13; color: Style.soft }
    Repeater {
        model: l.entries || []
        Item {
            id: row
            required property var modelData
            readonly property real share: modelData.amount / l.most
            width: l.width; height: 42
            AppIcon { y: 9; width: 22; height: 22; source: row.modelData.icon; name: row.modelData.name }
            Label { x: 36; width: parent.width - 36 - amount.width - 10; height: 40; verticalAlignment: Text.AlignVCenter; text: row.modelData.name }
            Label { id: amount; anchors.right: parent.right; height: 40; verticalAlignment: Text.AlignVCenter; text: row.modelData.value; font.weight: Font.Medium }
            Rectangle { x: 36; y: 40; width: parent.width - 36; height: 1; color: Style.line }
            Rectangle { x: 36; y: 39; width: Math.max(3, (parent.width - 36) * row.share); height: 2; radius: 1
                gradient: Gradient { orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Style.dawn(0.12, 0.7) }
                    GradientStop { position: 0.5; color: Style.dawn(0.5 * row.share + 0.06, 0.85) }
                    GradientStop { position: 1; color: Style.dawn(row.share) } } }
        }
    }
    Label { visible: !(l.entries && l.entries.length); height: 42; verticalAlignment: Text.AlignVCenter; text: l.waiting; color: Style.faint }
}
