import QtQuick
// A line with something at each end.
Item {
    property alias start: a.text
    property alias end: c.text
    property bool alert: false
    width: parent.width; height: 14
    Txt { id: a; y: 12 - baselineOffset; color: parent.alert ? Style.accent : Style.soft; font.weight: Font.Normal }
    Txt { id: c; y: 12 - baselineOffset; anchors.right: parent.right; color: Style.soft; font.weight: Font.Normal }
}
