import QtQuick
// A share as a row of cells; the last filled one carries the accent.
Item {
    id: c
    property real share: 0          // 0..100
    property int count: 30
    property color blank: Style.raised
    readonly property int filled: Style.known(share) && share > 0 ? Math.max(1, Math.min(count, Math.round(share / 100 * count))) : 0
    readonly property real pitch: (width + 4) / count
    implicitHeight: 28
    Repeater {
        model: c.count
        Rectangle {
            required property int index
            x: Math.round(index * c.pitch); width: Math.round((index + 1) * c.pitch) - x - 4; height: c.height; radius: 3
            color: index === c.filled - 1 ? Style.accent : index < c.filled ? Style.text : c.blank
        }
    }
}
