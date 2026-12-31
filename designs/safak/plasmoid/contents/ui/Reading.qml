import QtQuick
// Two lines: a quiet word and its value. minimum keeps the piece from changing width with every sample.
Item {
    id: r
    property string word
    property string value
    property string unit
    property color unitColor: "#d3d3dc"
    property real minimum: 0
    property real maximum: 1000
    property string widest                  // the longest value and unit there can be: with them the width never changes
    property string widestUnit
    readonly property TextMetrics most: TextMetrics { font: v.font; text: r.widest }
    readonly property TextMetrics mostUnit: TextMetrics { font: u.font; text: r.widestUnit }
    width: Math.min(maximum, Math.max(minimum, w.implicitWidth, widest ? Math.ceil(most.advanceWidth + (widestUnit ? mostUnit.advanceWidth + 4 : 0)) + 1 : v.implicitWidth + (unit ? u.implicitWidth + 4 : 0))); height: 56
    Label { id: w; y: 8; width: parent.width; text: r.word; font.pixelSize: 12; color: Style.soft }
    Label { id: v; y: 23; width: Math.min(implicitWidth, r.width); text: r.value; font.pixelSize: 17; font.weight: Font.Medium }
    Label { id: u; visible: r.unit !== ""; anchors.baseline: v.baseline; x: v.width + 4; text: r.unit; font.pixelSize: 13; color: r.unitColor }
}
