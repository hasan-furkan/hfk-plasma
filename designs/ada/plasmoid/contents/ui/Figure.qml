import QtQuick
import QtQuick.Layouts
// The one large number of a panel, with a quiet second fact opposite on the same baseline.
Item {
    id: f
    property string value
    property string unit
    property string side
    property string sideNote
    property int size: 56
    Layout.fillWidth: true
    implicitHeight: Math.round(size * 0.86)
    T { id: v; x: -Math.round(f.size * 0.05); anchors.baseline: parent.bottom; anchors.baselineOffset: -2; text: f.value; font.family: Style.figure; font.pixelSize: f.size; font.weight: Font.Light; font.letterSpacing: -f.size * 0.03 }
    T { anchors.left: v.right; anchors.leftMargin: 8; anchors.baseline: v.baseline; text: f.unit; font.family: Style.figure; font.pixelSize: Math.round(f.size * 0.36); color: Style.soft }
    T { id: n; anchors.right: parent.right; anchors.baseline: v.baseline; text: f.sideNote; color: Style.soft; font.pixelSize: 13 }
    T { anchors.right: parent.right; anchors.baseline: n.baseline; anchors.baselineOffset: f.sideNote ? -20 : 0; text: f.side; font.pixelSize: 17; font.weight: Font.Medium; font.family: Style.figure }
}
