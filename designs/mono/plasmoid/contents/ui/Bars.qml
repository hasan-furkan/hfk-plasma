import QtQuick
// The last samples as plain bars; the newest one carries the accent.
Item {
    id: b
    property var values: []
    property int count: 60
    property real ceiling: 100
    readonly property real pitch: (width + 2) / count
    Repeater {
        model: b.count
        Rectangle {
            required property int index
            readonly property int at: (b.values ? b.values.length : 0) - b.count + index
            readonly property real v: at >= 0 && Style.known(b.values[at]) ? b.values[at] : 0
            x: Math.round(index * b.pitch); width: Math.round((index + 1) * b.pitch) - x - 2
            height: Math.max(3, Math.round(b.height * Math.min(1, v / b.ceiling))); y: b.height - height
            radius: 1.5
            color: index === b.count - 1 ? Style.accent : at >= 0 ? "#6a6e71" : Style.raised
        }
    }
}
