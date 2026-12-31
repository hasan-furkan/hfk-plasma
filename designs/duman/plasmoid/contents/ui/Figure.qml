import QtQuick
import QtQuick.Layouts
// A number in the dock with a fixed width, so that the pieces keep their places when the value changes.
Label {
    id: f
    property string widest: Style.pct(88)
    readonly property TextMetrics room: TextMetrics { font: f.font; text: f.widest }
    font.weight: Font.DemiBold
    elide: Text.ElideNone            // "100%" may use part of the gap on its right
    Layout.preferredWidth: Math.ceil(room.advanceWidth) + 1
}
