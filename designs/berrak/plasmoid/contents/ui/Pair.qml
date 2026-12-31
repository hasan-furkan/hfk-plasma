import QtQuick
// The one text layout of the dock: a line that matters over a line that explains.
Item {
    id: p
    property string value
    property string unit
    property string label
    property bool unitFirst: false
    property int size: Style.figure
    implicitWidth: Math.max(line.width, below.implicitWidth)
    height: 56
    Row {
        id: line
        y: 6; spacing: p.unitFirst ? 1 : 4
        layoutDirection: p.unitFirst ? Qt.RightToLeft : Qt.LeftToRight
        Label { id: v; text: p.value; font.pixelSize: p.size; font.weight: Font.Medium; height: 24; verticalAlignment: Text.AlignVCenter }
        Label { visible: p.unit !== ""; text: p.unit; font.pixelSize: Style.note; color: Style.soft; anchors.baseline: v.baseline }
    }
    Label { id: below; y: 28; height: 16; verticalAlignment: Text.AlignVCenter; width: p.width > 0 ? p.width : implicitWidth; text: p.label; font.pixelSize: Style.small; color: Style.soft }
}
