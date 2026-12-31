import QtQuick
// Two small lines beside a figure: the first hangs from the top of the digits, the second stands on their baseline.
Item {
    id: c
    property string over
    property string under
    property color color: Style.text
    property color quiet: Style.soft
    property real limit: 200
    implicitHeight: 24
    implicitWidth: Math.ceil(Math.min(limit, Math.max(a.implicitWidth, b.implicitWidth)))
    Txt { id: a; width: parent.width; text: c.over; color: c.color; font.pixelSize: 13; y: (c.under ? 9 : 16) - baselineOffset }
    Txt { id: b; width: parent.width; text: c.under; color: c.quiet; font.pixelSize: 13; y: 24 - baselineOffset }
}
